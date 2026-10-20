package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.Product;
import com.shopduck.model.ProductReview;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.text.Normalizer;
import java.util.List;
import java.util.regex.Pattern;

@WebServlet("/product-detail")
public class ProductDetailServlet extends HttpServlet {

    private static final Pattern SHOE_PATTERN = Pattern.compile("\\b(giay|sneaker|dep|sandal|boot|boots)\\b");
    private static final Pattern PANTS_PATTERN = Pattern.compile("\\b(quan|jean|jeans|kaki|khaki)\\b");
    private static final Pattern LETTER_PANTS_PATTERN = Pattern.compile(
            "\\b(nu|ni|jogger|short|dui|the thao|ong loe|ong rong|legging|culottes|sweatpant|sweatpants|track|chun)\\b|\\bquan\\s+thun\\b"
    );

    private final ProductDAO productDAO = new ProductDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    /**
     * Resolve product size category: "shoes" (39-44), "pants" (29-34), or "letter" (S-XXL).
     * Women's, fleece, jogger, short, and flared pants use letter sizes rather than waist numbers.
     */
    public static String resolveSizeType(Product product) {
        if (product == null) {
            return "letter";
        }
        String combined = String.join(" ",
                product.getName() != null ? product.getName() : "",
                product.getCategoryName() != null ? product.getCategoryName() : "",
                product.getSubCategoryName() != null ? product.getSubCategoryName() : "");
        String nfd = Normalizer.normalize(combined, Normalizer.Form.NFD);
        String norm = nfd.replaceAll("\\p{M}", "").replace("đ", "d").replace("Đ", "D").toLowerCase();

        if (SHOE_PATTERN.matcher(norm).find()) {
            return "shoes";
        }
        if (PANTS_PATTERN.matcher(norm).find() && !LETTER_PANTS_PATTERN.matcher(norm).find()) {
            return "pants";
        }
        return "letter";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            int id = Integer.parseInt(idParam);

            Product product = productDAO.getProductById(id);

            if (product == null) {
                response.sendRedirect(request.getContextPath() + "/");
                return;
            }

            // Lấy danh sách tồn kho theo từng màu sắc
            java.util.List<com.shopduck.model.ProductColorQuantity> colorQuantities = productDAO.getProductColorQuantities(id);
            product.setColorQuantities(colorQuantities);

            java.util.Map<String, Integer> colorStockMap = new java.util.HashMap<>();
            if (colorQuantities != null) {
                for (com.shopduck.model.ProductColorQuantity cq : colorQuantities) {
                    if (cq.getColorName() != null) {
                        colorStockMap.put(cq.getColorName().trim().toLowerCase(), cq.getQuantity());
                    }
                }
            }

            java.util.List<com.shopduck.model.ProductImage> productImages = productDAO.getProductImages(id);

            // Tách riêng danh sách phân loại Màu sắc thực sự (loại bỏ ảnh góc chụp chi tiết)
            java.util.Set<String> seenColors = new java.util.LinkedHashSet<>();
            java.util.List<com.shopduck.model.ProductImage> colorVariants = new java.util.ArrayList<>();
            String[] angleKeywords = {
                "mặt trước", "mặt sau", "cận chất vải", "cận vải", "bo cổ", "bo tay", 
                "chi tiết", "logo", "tag mác", "khóa kéo", "dây rút", "mác áo", 
                "góc chụp", "ảnh phụ", "default", "mặc định"
            };

            for (com.shopduck.model.ProductImage img : productImages) {
                String cName = img.getColorName();
                if (cName != null && !cName.isBlank()) {
                    String lower = cName.trim().toLowerCase();
                    boolean isAngle = false;
                    for (String kw : angleKeywords) {
                        if (lower.contains(kw)) {
                            isAngle = true;
                            break;
                        }
                    }
                    if (!isAngle && !seenColors.contains(lower)) {
                        seenColors.add(lower);
                        Integer stock = colorStockMap.get(lower);
                        img.setQuantity(stock != null ? stock : 0);
                        colorVariants.add(img);
                    }
                }
            }

            // Bổ sung các màu có trong bảng phân loại số lượng nhưng chưa có ảnh riêng
            if (colorQuantities != null) {
                for (com.shopduck.model.ProductColorQuantity cq : colorQuantities) {
                    if (cq.getColorName() != null && !cq.getColorName().isBlank()) {
                        String lower = cq.getColorName().trim().toLowerCase();
                        if (!seenColors.contains(lower) && !lower.equals("mặc định") && !lower.equals("default")) {
                            seenColors.add(lower);
                            com.shopduck.model.ProductImage pi = new com.shopduck.model.ProductImage();
                            pi.setProductId(id);
                            pi.setImageUrl(product.getImage());
                            pi.setColorName(cq.getColorName());
                            pi.setColorCode(cq.getColorCode());
                            pi.setQuantity(cq.getQuantity());
                            colorVariants.add(pi);
                        }
                    }
                }
            }

            // Nếu không có màu nào phân tách, tạo 1 màu mặc định mang toàn bộ tồn kho của sản phẩm
            if (colorVariants.isEmpty()) {
                com.shopduck.model.ProductImage pi = new com.shopduck.model.ProductImage();
                pi.setProductId(id);
                pi.setImageUrl(product.getImage());
                pi.setColorName("Mặc định");
                pi.setColorCode("#111827");
                pi.setQuantity(product.getStock());
                colorVariants.add(pi);
            }

            // === ĐÁNH GIÁ SẢN PHẨM THẬT TỪ KHÁCH HÀNG ===
            List<ProductReview> reviews = reviewDAO.getReviewsByProductId(id);
            int reviewCount = reviewDAO.countByProductId(id);
            double avgRating = reviewDAO.getAverageRating(id);
            int[] ratingDist = reviewDAO.getRatingDistribution(id);

            // Kiểm tra khách hàng hiện tại đã mua & đã đánh giá chưa
            boolean canReview = false;
            boolean alreadyReviewed = false;
            Object custIdObj = request.getSession(false) != null
                    ? request.getSession(false).getAttribute("customerId") : null;
            if (custIdObj != null) {
                int custId = (Integer) custIdObj;
                canReview = reviewDAO.hasCustomerPurchasedProduct(custId, id);
                alreadyReviewed = reviewDAO.hasCustomerReviewed(custId, id);
            }

            String sizeType = resolveSizeType(product);
            request.setAttribute("product", product);
            request.setAttribute("sizeType", sizeType);
            request.setAttribute("isShoes", "shoes".equals(sizeType));
            request.setAttribute("isPants", "pants".equals(sizeType));
            request.setAttribute("productImages", productImages);
            request.setAttribute("colorVariants", colorVariants);
            request.setAttribute("colorQuantities", colorQuantities);
            request.setAttribute("colorStockMap", colorStockMap);
            request.setAttribute("reviews", reviews);
            request.setAttribute("reviewCount", reviewCount);
            request.setAttribute("avgRating", avgRating);
            request.setAttribute("ratingDist", ratingDist);
            request.setAttribute("canReview", canReview);
            request.setAttribute("alreadyReviewed", alreadyReviewed);

            request.getRequestDispatcher("/product-detail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/");
        } catch (Exception e) {
            throw new ServletException("Không tải được sản phẩm", e);
        }
    }
}