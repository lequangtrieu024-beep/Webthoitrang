package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Cart;
import com.shopduck.model.CartItem;
import com.shopduck.model.Customer;
import com.shopduck.model.Order;
import com.shopduck.service.OrderService;
import com.shopduck.service.OrderService.CheckoutCommand;
import com.shopduck.service.OrderService.CheckoutResult;
import com.shopduck.service.OrderService.CheckoutValidationException;
import com.shopduck.service.WalletService.InsufficientFundsException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(CheckoutServlet.class);
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final OrderService orderService = new OrderService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        // BẮT BUỘC ĐĂNG NHẬP ĐỂ THANH TOÁN
        Integer customerId = (Integer) session.getAttribute("customerId");
        if (customerId == null) {
            String redirectUrl = request.getContextPath() + "/checkout" + (request.getQueryString() != null ? "?" + request.getQueryString() : "");
            response.sendRedirect(request.getContextPath() + "/login?redirect=" +
                    java.net.URLEncoder.encode(redirectUrl, java.nio.charset.StandardCharsets.UTF_8) + "&msg=checkout");
            return;
        }

        boolean isBuyNow = "true".equalsIgnoreCase(request.getParameter("buyNow")) 
                || Boolean.TRUE.equals(session.getAttribute("isBuyNow"));

        Cart cart = null;
        if (isBuyNow) {
            cart = (Cart) session.getAttribute("buyNowCart");
            if (cart == null || cart.isEmpty()) {
                // Nếu buyNowCart hết hạn thì quay về trang trước hoặc cart
                response.sendRedirect(request.getContextPath() + "/cart");
                return;
            }
            request.setAttribute("isBuyNow", true);
        } else {
            // Thanh toán giỏ hàng thông thường -> xóa cờ buyNow thừa nếu có
            session.removeAttribute("buyNowCart");
            session.removeAttribute("isBuyNow");

            Cart mainCart = (Cart) session.getAttribute("cart");
            if (mainCart == null || mainCart.isEmpty()) {
                if (customerId != null) {
                    mainCart = new com.shopduck.dao.CartDAO().getCartByCustomerId(customerId);
                    session.setAttribute("cart", mainCart);
                }
            }

            if (mainCart == null || mainCart.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/cart");
                return;
            }

            // Kiểm tra các sản phẩm được chọn từ giỏ hàng để mua
            String[] selectedKeysParam = request.getParameterValues("selectedItem");
            if (selectedKeysParam != null && selectedKeysParam.length > 0) {
                session.setAttribute("selectedCheckoutKeys", new ArrayList<>(java.util.Arrays.asList(selectedKeysParam)));
            }

            @SuppressWarnings("unchecked")
            List<String> selectedCheckoutKeys = (List<String>) session.getAttribute("selectedCheckoutKeys");
            if (selectedCheckoutKeys != null && !selectedCheckoutKeys.isEmpty()) {
                Cart checkoutCart = new Cart();
                checkoutCart.setCouponCode(mainCart.getCouponCode());
                for (CartItem ci : mainCart.getItems()) {
                    if (selectedCheckoutKeys.contains(ci.getItemKey())) {
                        checkoutCart.addItem(ci.getProduct(), ci.getQuantity(), ci.getSize(), ci.getColor());
                    }
                }
                if (checkoutCart.isEmpty()) {
                    // Không khớp món nào do đã xóa hoặc đổi phiên bản, quay lại giỏ hàng
                    session.removeAttribute("selectedCheckoutKeys");
                    session.removeAttribute("activeCheckoutCart");
                    response.sendRedirect(request.getContextPath() + "/cart");
                    return;
                }
                cart = checkoutCart;
                session.setAttribute("activeCheckoutCart", checkoutCart);
            } else {
                session.removeAttribute("activeCheckoutCart");
                cart = mainCart;
            }

            request.setAttribute("isBuyNow", false);
        }

        // Tự động điền dữ liệu khách hàng đã đăng nhập
        Customer customer = customerDAO.getCustomerById(customerId);
        request.setAttribute("customer", customer);

        CustomerDAO.LinkedWalletInfo walletInfo = customerDAO.getLinkedWalletInfo(customerId);
        if (walletInfo != null) {
            session.setAttribute("linkedWalletType", walletInfo.type);
            String typeName = switch (walletInfo.type.toLowerCase()) {
                case "zalopay" -> "Ví ZaloPay";
                case "vnpay" -> "Ví VNPAY";
                default -> "Ví MoMo";
            };
            session.setAttribute("linkedWalletTypeName", typeName);
            session.setAttribute("linkedWalletPhone", walletInfo.phone);
            session.setAttribute("linkedWalletName", walletInfo.name);
            session.setAttribute("walletBalance", walletInfo.balance);
        } else {
            // Khách hàng chưa liên kết ví thật, dọn dẹp session để không hiển thị ví ảo
            session.removeAttribute("linkedWalletType");
            session.removeAttribute("linkedWalletTypeName");
            session.removeAttribute("linkedWalletPhone");
            session.removeAttribute("linkedWalletName");
            session.removeAttribute("walletBalance");
        }

        request.setAttribute("cart", cart);
        request.setAttribute("bankAccount", new com.shopduck.dao.BankAccountDAO().getActive());
        request.setAttribute("activeCoupons", new com.shopduck.dao.CouponDAO().getActiveAvailable());
        request.getRequestDispatcher("/checkout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        // BẮT BUỘC ĐĂNG NHẬP ĐỂ THANH TOÁN
        Integer customerId = (Integer) session.getAttribute("customerId");
        if (customerId == null) {
            String redirectUrl = request.getContextPath() + "/checkout";
            response.sendRedirect(request.getContextPath() + "/login?redirect=" +
                    java.net.URLEncoder.encode(redirectUrl, java.nio.charset.StandardCharsets.UTF_8) + "&msg=checkout");
            return;
        }

        boolean isBuyNow = "true".equalsIgnoreCase(request.getParameter("buyNow")) 
                || Boolean.TRUE.equals(session.getAttribute("isBuyNow"));

        Cart cart = null;
        if (isBuyNow) {
            cart = (Cart) session.getAttribute("buyNowCart");
        } else if (session.getAttribute("activeCheckoutCart") != null) {
            cart = (Cart) session.getAttribute("activeCheckoutCart");
        } else {
            cart = (Cart) session.getAttribute("cart");
        }

        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        String fullname = request.getParameter("fullname");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String city = request.getParameter("city");
        String district = request.getParameter("district");
        String payment = request.getParameter("payment");
        String coupon = request.getParameter("coupon");

        // Kiểm tra hợp lệ dữ liệu form
        if (fullname == null || fullname.trim().isEmpty() ||
            phone == null || phone.trim().isEmpty() ||
            address == null || address.trim().isEmpty()) {

            request.setAttribute("errorMessage", "Vui lòng nhập đầy đủ thông tin nhận hàng!");
            request.setAttribute("cart", cart);
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
            return;
        }

        String streetAddress = address.trim();
        String cleanDistrict = district != null ? district.trim() : "";
        String cleanCity = city != null ? city.trim() : "";

        // Tránh lặp lại Quận/Huyện, Tỉnh/Thành phố nếu trong chuỗi địa chỉ đã có sẵn
        StringBuilder fullAddress = new StringBuilder(streetAddress);
        if (!cleanDistrict.isEmpty() && !streetAddress.toLowerCase().contains(cleanDistrict.toLowerCase())) {
            fullAddress.append(", ").append(cleanDistrict);
        }
        if (!cleanCity.isEmpty() && !streetAddress.toLowerCase().contains(cleanCity.toLowerCase())) {
            fullAddress.append(", ").append(cleanCity);
        }

        String finalShippingAddress = fullAddress.toString();
        if (finalShippingAddress.length() > 490) {
            finalShippingAddress = finalShippingAddress.substring(0, 490);
        }

        // Kiểm tra thông tin ví đã liên kết thực tế từ Database
        CustomerDAO.LinkedWalletInfo realWalletInfo = customerDAO.getLinkedWalletInfo(customerId);
        
        if (realWalletInfo != null) {
            session.setAttribute("linkedWalletType", realWalletInfo.type);
            String typeName = switch (realWalletInfo.type.toLowerCase()) {
                case "zalopay" -> "Ví ZaloPay";
                case "vnpay" -> "Ví VNPAY";
                default -> "Ví MoMo";
            };
            session.setAttribute("linkedWalletTypeName", typeName);
            session.setAttribute("linkedWalletPhone", realWalletInfo.phone);
            session.setAttribute("linkedWalletName", realWalletInfo.name);
            session.setAttribute("walletBalance", realWalletInfo.balance);
        } else {
            session.removeAttribute("linkedWalletType");
            session.removeAttribute("linkedWalletTypeName");
            session.removeAttribute("linkedWalletPhone");
            session.removeAttribute("linkedWalletName");
            session.removeAttribute("walletBalance");
        }

        // Chuẩn hóa phương thức thanh toán
        String paymentMethod = "COD";
        boolean isLinkedWalletPay = false;

        if ("bank".equalsIgnoreCase(payment)) {
            paymentMethod = "BANK";
        } else if ("cod".equalsIgnoreCase(payment)) {
            paymentMethod = "COD";
        } else if ("wallet".equalsIgnoreCase(payment) || "linked_wallet".equalsIgnoreCase(payment) || "linked_momo".equalsIgnoreCase(payment)) {
            paymentMethod = "MOMO";
            isLinkedWalletPay = realWalletInfo != null;
        } else if ("momo".equalsIgnoreCase(payment) || "momo_gateway".equalsIgnoreCase(payment)
                || "ewallet".equalsIgnoreCase(payment)) {
            paymentMethod = "MOMO";
        }

        String effectiveCouponCode = coupon != null && !coupon.trim().isEmpty() ? coupon.trim() : cart.getCouponCode();

        CheckoutCommand cmd = new CheckoutCommand();
        cmd.customerId = customerId;
        cmd.fullName = fullname.trim();
        cmd.email = email != null ? email.trim() : "";
        cmd.phone = phone.trim();
        cmd.streetAddress = streetAddress;
        cmd.fullShippingAddress = finalShippingAddress;
        cmd.paymentMethod = paymentMethod;
        cmd.linkedWalletPay = isLinkedWalletPay;
        cmd.couponCode = effectiveCouponCode;
        cmd.cart = cart;

        try {
            CheckoutResult result = orderService.placeOrderAtomic(cmd);
            Order order = result.order;

            if (isLinkedWalletPay && result.newWalletBalance != null) {
                double newBal = result.newWalletBalance.doubleValue();
                session.setAttribute("walletBalance", newBal);
                session.setAttribute("lastDeductedAmount", result.grandTotal.doubleValue());
                session.setAttribute("lastRemainingBalance", newBal);
                session.setAttribute("lastWalletTxnId", "ORDER_PAY:" + order.getCode());
            } else {
                session.removeAttribute("lastDeductedAmount");
                session.removeAttribute("lastRemainingBalance");
                session.removeAttribute("lastWalletTxnId");
            }

            // Đồng bộ lại dữ liệu trong session người dùng
            session.setAttribute("fullName", fullname.trim());
            session.setAttribute("customerName", fullname.trim());
            session.setAttribute("phone", phone.trim());
            session.setAttribute("address", streetAddress);

            // Dọn dẹp giỏ hàng đã thanh toán
            cleanupCartAfterOrder(session, customerId, isBuyNow, cart);

            // Lưu đơn hàng và đánh dấu phiên hiện tại được phép xem /order-success
            session.setAttribute("lastOrder", order);
            session.setAttribute("lastOrderDetails", result.details);
            grantOrderViewAccess(session, order.getCode());

            response.sendRedirect(request.getContextPath() + "/order-success?code=" + order.getCode());

        } catch (InsufficientFundsException ife) {
            double latestBal = ife.getAvailableBalance() != null ? ife.getAvailableBalance().doubleValue() : customerDAO.getWalletBalance(customerId);
            BigDecimal required = ife.getRequiredAmount() != null ? ife.getRequiredAmount() : BigDecimal.ZERO;
            session.setAttribute("walletBalance", latestBal);
            request.setAttribute("errorMessage", "Số dư ví " + session.getAttribute("linkedWalletTypeName")
                    + " không đủ để thanh toán (Hiện có: " + String.format("%,.0f", latestBal)
                    + "đ, cần: " + String.format("%,.0f", required.doubleValue()) + "đ). Vui lòng chọn COD hoặc Chuyển khoản VietQR!");
            request.setAttribute("cart", cart);
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        } catch (CheckoutValidationException cve) {
            request.setAttribute("errorMessage", cve.getMessage());
            request.setAttribute("cart", cart);
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        } catch (Exception e) {
            LOG.error("Lỗi hoàn tất đơn hàng cho customerId={}", customerId, e);
            request.setAttribute("errorMessage", "Không thể hoàn tất đơn hàng. Vui lòng thử lại sau.");
            request.setAttribute("cart", cart);
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        }
    }

    @SuppressWarnings("unchecked")
    private static void grantOrderViewAccess(HttpSession session, String orderCode) {
        if (session == null || orderCode == null || orderCode.isBlank()) {
            return;
        }
        Object existing = session.getAttribute("authorizedOrderCodes");
        Set<String> codes = (existing instanceof Set<?> set)
                ? new HashSet<>((Set<String>) set)
                : new HashSet<>();
        codes.add(orderCode.trim().toUpperCase());
        session.setAttribute("authorizedOrderCodes", codes);
    }

    // Dọn dẹp giỏ hàng sau khi đặt hàng thành công:
    // - Nếu Mua ngay: chỉ dọn dẹp buyNowCart.
    // - Nếu Thanh toán các món được chọn từ giỏ hàng: chỉ xóa các món đã mua khỏi session và CSDL, giữ nguyên các món chưa chọn.
    // - Nếu Thanh toán toàn bộ giỏ hàng: xóa sạch giỏ hàng.
    private void cleanupCartAfterOrder(HttpSession session, Integer customerId, boolean isBuyNow, Cart cart) {
        if (isBuyNow) {
            session.removeAttribute("buyNowCart");
            session.removeAttribute("isBuyNow");
        } else if (session.getAttribute("activeCheckoutCart") != null) {
            Cart mainCart = (Cart) session.getAttribute("cart");
            Cart activeCart = (Cart) session.getAttribute("activeCheckoutCart");
            com.shopduck.dao.CartDAO cartDAO = new com.shopduck.dao.CartDAO();
            if (mainCart != null && activeCart != null) {
                for (CartItem ci : activeCart.getItems()) {
                    mainCart.removeItem(ci.getItemKey());
                    if (customerId != null && ci.getProduct() != null) {
                        cartDAO.removeItem(customerId, ci.getProduct().getId(), ci.getSize(), ci.getColor());
                    }
                }
                if (mainCart.isEmpty()) {
                    session.removeAttribute("cart");
                } else {
                    session.setAttribute("cart", mainCart);
                }
            }
            session.removeAttribute("activeCheckoutCart");
            session.removeAttribute("selectedCheckoutKeys");
        } else {
            if (cart != null) {
                cart.clear();
            }
            session.removeAttribute("cart");
            if (customerId != null) {
                new com.shopduck.dao.CartDAO().clearCart(customerId);
            }
        }
    }
}
