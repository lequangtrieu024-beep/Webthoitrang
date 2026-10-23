package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.model.Cart;
import com.shopduck.model.CartItem;
import com.shopduck.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.NumberFormat;
import java.util.Locale;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final com.shopduck.dao.CartDAO cartDAO = new com.shopduck.dao.CartDAO();
    private final Locale vnLocale = new Locale.Builder().setLanguage("vi").setRegion("VN").build();
    private final NumberFormat currencyFormatter = NumberFormat.getNumberInstance(vnLocale);

    private Cart getOrCreateCart(HttpSession session) {
        Cart cart = (Cart) session.getAttribute("cart");
        if (cart == null) {
            Integer customerId = (Integer) session.getAttribute("customerId");
            if (customerId != null) {
                cart = cartDAO.getCartByCustomerId(customerId);
            } else {
                cart = new Cart();
            }
            session.setAttribute("cart", cart);
        }
        return cart;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);
        Cart cart = getOrCreateCart(session);

        String action = request.getParameter("action");

        // Trả về số lượng badge qua JSON (phục vụ cập nhật realtime trên header các trang)
        if ("count".equalsIgnoreCase(action)) {
            response.setContentType("application/json; charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.write("{\"success\": true, \"count\": " + cart.getTotalQuantity() + "}");
            }
            return;
        }

        // Khi vào trang giỏ hàng, reset trạng thái chọn lọc thanh toán tạm thời
        session.removeAttribute("selectedCheckoutKeys");
        session.removeAttribute("activeCheckoutCart");

        // Chuyển tới giao diện giỏ hàng
        request.setAttribute("cart", cart);
        request.getRequestDispatcher("/cart.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(true);
        Cart cart = getOrCreateCart(session);

        String action = request.getParameter("action");
        if (action == null) {
            action = "";
        }

        try {
            switch (action.toLowerCase()) {
                case "add": {
                    // KIỂM TRA ĐĂNG NHẬP TRƯỚC KHI THÊM VÀO GIỎ HÀNG
                    Integer customerId = (Integer) session.getAttribute("customerId");
                    if (customerId == null) {
                        out.write("{\"success\": false, \"requireLogin\": true, \"message\": \"Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng!\"}");
                        return;
                    }

                    String productIdStr = request.getParameter("productId");
                    String quantityStr = request.getParameter("quantity");
                    String size = request.getParameter("size");
                    String color = request.getParameter("color");

                    if (productIdStr == null || productIdStr.trim().isEmpty()) {
                        out.write("{\"success\": false, \"message\": \"Thiếu mã sản phẩm!\"}");
                        return;
                    }

                    int productId = Integer.parseInt(productIdStr.trim());
                    int quantity = 1;
                    if (quantityStr != null && !quantityStr.trim().isEmpty()) {
                        try {
                            quantity = Math.max(1, Integer.parseInt(quantityStr.trim()));
                        } catch (NumberFormatException ignored) {
                            quantity = 1;
                        }
                    }

                    Product product = productDAO.getProductById(productId);
                    if (product == null) {
                        out.write("{\"success\": false, \"message\": \"Sản phẩm không tồn tại!\"}");
                        return;
                    }

                    if ("inactive".equalsIgnoreCase(product.getStatus()) || product.getStock() <= 0) {
                        out.write("{\"success\": false, \"message\": \"Sản phẩm đã hết hàng hoặc ngừng kinh doanh!\"}");
                        return;
                    }

                    if (color != null && !color.isBlank() && !color.equalsIgnoreCase("Mặc định")) {
                        java.util.List<com.shopduck.model.ProductColorQuantity> colorList = productDAO.getProductColorQuantities(productId);
                        for (com.shopduck.model.ProductColorQuantity cq : colorList) {
                            if (cq.getColorName() != null && cq.getColorName().trim().equalsIgnoreCase(color.trim())) {
                                if (cq.getQuantity() <= 0) {
                                    out.write("{\"success\": false, \"message\": \"Màu " + cq.getColorName() + " hiện đã hết hàng!\"}");
                                    return;
                                } else if (quantity > cq.getQuantity()) {
                                    out.write("{\"success\": false, \"message\": \"Màu " + cq.getColorName() + " chỉ còn " + cq.getQuantity() + " sản phẩm!\"}");
                                    return;
                                }
                                break;
                            }
                        }
                    }

                    cart.addItem(product, quantity, size, color);
                    session.setAttribute("cart", cart);
                    if (customerId != null) {
                        cartDAO.syncCartToDb(customerId, cart);
                    }

                    out.write(String.format(
                        Locale.US,
                        "{\"success\": true, \"message\": \"Đã thêm vào giỏ hàng!\", \"cartCount\": %d, \"totalAmount\": %.0f, \"productName\": \"%s\"}",
                        cart.getTotalQuantity(),
                        cart.getTotalAmount(),
                        escapeJson(product.getName())
                    ));
                    break;
                }

                case "buynow": {
                    Integer customerId = (Integer) session.getAttribute("customerId");
                    if (customerId == null) {
                        out.write("{\"success\": false, \"requireLogin\": true, \"message\": \"Vui lòng đăng nhập để tiến hành mua ngay!\"}");
                        return;
                    }

                    String productIdStr = request.getParameter("productId");
                    String quantityStr = request.getParameter("quantity");
                    String size = request.getParameter("size");
                    String color = request.getParameter("color");

                    if (productIdStr == null || productIdStr.trim().isEmpty()) {
                        out.write("{\"success\": false, \"message\": \"Thiếu mã sản phẩm!\"}");
                        return;
                    }

                    int productId = Integer.parseInt(productIdStr.trim());
                    int quantity = 1;
                    if (quantityStr != null && !quantityStr.trim().isEmpty()) {
                        try {
                            quantity = Math.max(1, Integer.parseInt(quantityStr.trim()));
                        } catch (NumberFormatException ignored) {
                            quantity = 1;
                        }
                    }

                    Product product = productDAO.getProductById(productId);
                    if (product == null) {
                        out.write("{\"success\": false, \"message\": \"Sản phẩm không tồn tại!\"}");
                        return;
                    }

                    if ("inactive".equalsIgnoreCase(product.getStatus()) || product.getStock() <= 0) {
                        out.write("{\"success\": false, \"message\": \"Sản phẩm đã hết hàng hoặc ngừng kinh doanh!\"}");
                        return;
                    }

                    if (color != null && !color.isBlank() && !color.equalsIgnoreCase("Mặc định")) {
                        java.util.List<com.shopduck.model.ProductColorQuantity> colorList = productDAO.getProductColorQuantities(productId);
                        for (com.shopduck.model.ProductColorQuantity cq : colorList) {
                            if (cq.getColorName() != null && cq.getColorName().trim().equalsIgnoreCase(color.trim())) {
                                if (cq.getQuantity() <= 0) {
                                    out.write("{\"success\": false, \"message\": \"Màu " + cq.getColorName() + " hiện đã hết hàng!\"}");
                                    return;
                                } else if (quantity > cq.getQuantity()) {
                                    out.write("{\"success\": false, \"message\": \"Màu " + cq.getColorName() + " chỉ còn " + cq.getQuantity() + " sản phẩm!\"}");
                                    return;
                                }
                                break;
                            }
                        }
                    }

                    // Tạo riêng 1 giỏ hàng độc lập chỉ chứa sản phẩm mua ngay, KHÔNG đụng chạm giỏ hàng chính (cart)
                    Cart buyNowCart = new Cart();
                    buyNowCart.addItem(product, quantity, size, color);
                    session.setAttribute("buyNowCart", buyNowCart);
                    session.setAttribute("isBuyNow", true);

                    out.write(String.format(
                        Locale.US,
                        "{\"success\": true, \"message\": \"Tiến hành thanh toán!\", \"redirectUrl\": \"%s/checkout?buyNow=true\"}",
                        request.getContextPath()
                    ));
                    break;
                }

                case "update": {
                    String itemKey = request.getParameter("itemKey");
                    String quantityStr = request.getParameter("quantity");

                    if (itemKey == null || quantityStr == null) {
                        out.write("{\"success\": false, \"message\": \"Thiếu thông tin cập nhật!\"}");
                        return;
                    }

                    int quantity = Integer.parseInt(quantityStr.trim());
                    boolean updated = cart.updateQuantity(itemKey, quantity);
                    session.setAttribute("cart", cart);

                    Integer customerId = (Integer) session.getAttribute("customerId");
                    if (customerId != null) {
                        cartDAO.syncCartToDb(customerId, cart);
                    }

                    // Tìm subtotal của item vừa update (nếu còn)
                    double itemSubtotal = 0.0;
                    for (CartItem ci : cart.getItems()) {
                        if (ci.getItemKey().equalsIgnoreCase(itemKey) || 
                            itemKey.contains(String.valueOf(ci.getProduct().getId()))) {
                            itemSubtotal = ci.getSubtotal();
                            break;
                        }
                    }

                    out.write(String.format(
                        Locale.US,
                        "{\"success\": %b, \"cartCount\": %d, \"totalAmount\": %.0f, \"formattedTotal\": \"%sđ\", \"itemSubtotal\": %.0f, \"formattedItemSubtotal\": \"%sđ\", \"shippingFee\": %.0f, \"formattedShipping\": \"%s\", \"grandTotal\": %.0f, \"formattedGrandTotal\": \"%sđ\", \"isEmpty\": %b}",
                        updated,
                        cart.getTotalQuantity(),
                        cart.getTotalAmount(),
                        currencyFormatter.format(cart.getTotalAmount()),
                        itemSubtotal,
                        currencyFormatter.format(itemSubtotal),
                        cart.getShippingFee(),
                        cart.getShippingFee() == 0 ? "Miễn phí" : currencyFormatter.format(cart.getShippingFee()) + "đ",
                        cart.getGrandTotal(),
                        currencyFormatter.format(cart.getGrandTotal()),
                        cart.isEmpty()
                    ));
                    break;
                }

                case "remove": {
                    String itemKey = request.getParameter("itemKey");
                    if (itemKey == null || itemKey.trim().isEmpty()) {
                        out.write("{\"success\": false, \"message\": \"Thiếu mã món cần xóa!\"}");
                        return;
                    }

                    boolean removed = cart.removeItem(itemKey.trim());
                    session.setAttribute("cart", cart);

                    Integer customerId = (Integer) session.getAttribute("customerId");
                    if (customerId != null) {
                        cartDAO.syncCartToDb(customerId, cart);
                    }

                    out.write(String.format(
                        Locale.US,
                        "{\"success\": %b, \"message\": \"Đã xóa sản phẩm khỏi giỏ hàng!\", \"cartCount\": %d, \"totalAmount\": %.0f, \"formattedTotal\": \"%sđ\", \"shippingFee\": %.0f, \"formattedShipping\": \"%s\", \"grandTotal\": %.0f, \"formattedGrandTotal\": \"%sđ\", \"isEmpty\": %b}",
                        removed,
                        cart.getTotalQuantity(),
                        cart.getTotalAmount(),
                        currencyFormatter.format(cart.getTotalAmount()),
                        cart.getShippingFee(),
                        cart.getShippingFee() == 0 ? "Miễn phí" : currencyFormatter.format(cart.getShippingFee()) + "đ",
                        cart.getGrandTotal(),
                        currencyFormatter.format(cart.getGrandTotal()),
                        cart.isEmpty()
                    ));
                    break;
                }

                case "coupon": {
                    String code = request.getParameter("code");
                    Cart targetCart = (session.getAttribute("activeCheckoutCart") != null) 
                            ? (Cart) session.getAttribute("activeCheckoutCart") 
                            : cart;
                    if (code != null && "SHOPDUCK10".equalsIgnoreCase(code.trim())) {
                        cart.setCouponCode("SHOPDUCK10");
                        if (targetCart != cart) {
                            targetCart.setCouponCode("SHOPDUCK10");
                        }
                        double discount = targetCart.getDiscountAmount();
                        out.write(String.format(
                            Locale.US,
                            "{\"success\": true, \"message\": \"Áp dụng mã giảm giá 10%% thành công!\", \"discountAmount\": %.0f, \"formattedDiscount\": \"-%sđ\", \"grandTotal\": %.0f, \"formattedGrandTotal\": \"%sđ\"}",
                            discount,
                            currencyFormatter.format(discount),
                            targetCart.getGrandTotal(),
                            currencyFormatter.format(targetCart.getGrandTotal())
                        ));
                    } else {
                        cart.setCouponCode("");
                        if (targetCart != cart) {
                            targetCart.setCouponCode("");
                        }
                        out.write("{\"success\": false, \"message\": \"Mã giảm giá không hợp lệ hoặc đã hết hạn!\"}");
                    }
                    break;
                }

                case "clear": {
                    cart.clear();
                    session.setAttribute("cart", cart);
                    Integer customerId = (Integer) session.getAttribute("customerId");
                    if (customerId != null) {
                        cartDAO.clearCart(customerId);
                    }
                    out.write("{\"success\": true, \"message\": \"Đã làm trống giỏ hàng!\", \"cartCount\": 0, \"isEmpty\": true}");
                    break;
                }

                default:
                    out.write("{\"success\": false, \"message\": \"Thao tác không được hỗ trợ!\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"Lỗi: " + escapeJson(e.getMessage()) + "\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
