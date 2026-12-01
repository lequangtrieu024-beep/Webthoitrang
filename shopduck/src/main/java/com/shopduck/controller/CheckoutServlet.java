package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Cart;
import com.shopduck.model.CartItem;
import com.shopduck.model.Customer;
import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;
import com.shopduck.service.MoMoService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();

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
        boolean isMoMoGateway = false;

        if ("bank".equalsIgnoreCase(payment)) {
            paymentMethod = "BANK";
            isLinkedWalletPay = false;
        } else if ("cod".equalsIgnoreCase(payment)) {
            paymentMethod = "COD";
            isLinkedWalletPay = false;
        } else if ("wallet".equalsIgnoreCase(payment) || "linked_wallet".equalsIgnoreCase(payment) || "linked_momo".equalsIgnoreCase(payment)) {
            paymentMethod = "MOMO";
            if (realWalletInfo != null) {
                isLinkedWalletPay = true;
            } else {
                isLinkedWalletPay = false;
            }
            isMoMoGateway = false;
        } else if ("momo".equalsIgnoreCase(payment) || "momo_gateway".equalsIgnoreCase(payment)
                || "ewallet".equalsIgnoreCase(payment)) {
            paymentMethod = "MOMO";
            // Sử dụng mã QR MoMo VietQR thật (không redirect sang Sandbox bị lỗi 1005)
            isMoMoGateway = false;
            isLinkedWalletPay = false;
        }


        // Tạo mã đơn hàng duy nhất: DH + chuỗi số ngẫu nhiên 6 chữ số
        long randSuffix = (long) (Math.random() * 900000L) + 100000L;
        String orderCode = "DH" + randSuffix;

        // Xử lý kiểm tra và áp dụng mã giảm giá
        String effectiveCouponCode = coupon != null && !coupon.trim().isEmpty() ? coupon.trim() : cart.getCouponCode();
        double discountAmount = 0;
        com.shopduck.model.Coupon appliedCoupon = null;
        if (effectiveCouponCode != null && !effectiveCouponCode.isEmpty()) {
            com.shopduck.dao.CouponDAO cDao = new com.shopduck.dao.CouponDAO();
            appliedCoupon = cDao.getByCode(effectiveCouponCode);
            if (appliedCoupon != null && appliedCoupon.isValid() && appliedCoupon.getValidationMessage(cart.getTotalAmount()) == null) {
                discountAmount = appliedCoupon.calculateDiscount(cart.getTotalAmount());
            } else {
                appliedCoupon = null;
            }
        }

        double subtotal = cart.getTotalAmount();
        double shippingFee = cart.getShippingFee();
        double grandTotal = Math.max(0, subtotal + shippingFee - discountAmount);

        if (isLinkedWalletPay && grandTotal > 0) {
            double currentBalance = customerDAO.getWalletBalance(customerId);
            if (currentBalance < grandTotal) {
                request.setAttribute("errorMessage", "Số dư ví " + session.getAttribute("linkedWalletTypeName")
                        + " không đủ để thanh toán (Hiện có: " + String.format("%,.0f", currentBalance) + "đ, cần: " + String.format("%,.0f", grandTotal) + "đ). Vui lòng chọn COD hoặc Chuyển khoản VietQR!");
                request.setAttribute("cart", cart);
                request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                return;
            }
        }

        Order order = new Order();
        order.setCode(orderCode);
        order.setCustomerId(customerId);
        order.setCustomerName(fullname.trim());
        order.setCustomerEmail(email != null ? email.trim() : "");
        order.setCustomerPhone(phone.trim());
        order.setShippingAddress(finalShippingAddress);
        order.setPaymentMethod(paymentMethod);
        order.setStatus((isLinkedWalletPay && grandTotal <= 0) ? "processing" : "pending");
        order.setTotalAmount(BigDecimal.valueOf(grandTotal));
        order.setCouponCode(appliedCoupon != null ? appliedCoupon.getCode() : null);
        order.setDiscountAmount(BigDecimal.valueOf(discountAmount));

        List<OrderDetail> details = new ArrayList<>();
        for (CartItem ci : cart.getItems()) {
            OrderDetail d = new OrderDetail();
            d.setProductId(ci.getProduct().getId());
            d.setProductName(ci.getProduct().getName());
            d.setSize(ci.getSize() != null && !ci.getSize().isBlank() ? ci.getSize() : "M");
            d.setColor(ci.getColor() != null && !ci.getColor().isBlank() ? ci.getColor() : "Mặc định");
            d.setQuantity(ci.getQuantity());
            d.setPrice(BigDecimal.valueOf(ci.getProduct().getPrice()));
            d.setSubtotal(BigDecimal.valueOf(ci.getSubtotal()));
            details.add(d);
        }

        try {
            int orderId = orderDAO.createOrder(order, details);
            order.setId(orderId);

            // Nếu thanh toán bằng Ví liên kết: trừ tiền nguyên tử qua bảng sổ cái wallet_transactions
            if (isLinkedWalletPay && grandTotal > 0) {
                double newBalance = customerDAO.debitWalletForOrder(customerId, BigDecimal.valueOf(grandTotal), orderCode);
                if (newBalance < 0) {
                    orderDAO.cancelOrder(orderId, customerId, "Hủy tự động do số dư ví không đủ khi hạch toán");
                    double latestBal = customerDAO.getWalletBalance(customerId);
                    session.setAttribute("walletBalance", latestBal);
                    request.setAttribute("errorMessage", "Số dư ví không đủ để hoàn tất thanh toán. Vui lòng chọn phương thức thanh toán khác!");
                    request.setAttribute("cart", cart);
                    request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                    return;
                }
                orderDAO.updateOrderStatus(orderId, "processing");
                order.setStatus("processing");
                session.setAttribute("walletBalance", newBalance);
                session.setAttribute("lastDeductedAmount", grandTotal);
                session.setAttribute("lastRemainingBalance", newBalance);
                session.setAttribute("lastWalletTxnId", "ORDER_PAY:" + orderCode);
            } else {
                session.removeAttribute("lastDeductedAmount");
                session.removeAttribute("lastRemainingBalance");
                session.removeAttribute("lastWalletTxnId");
            }

            // Tăng số lượt sử dụng mã khuyến mãi
            if (appliedCoupon != null) {
                new com.shopduck.dao.CouponDAO().incrementUsedCount(appliedCoupon.getCode());
            }

            // Cập nhật thông tin nhận hàng mới nhất của khách hàng vào database (lưu địa chỉ đường phố để tránh lặp)
            customerDAO.updateCustomerShippingInfo(customerId, fullname.trim(), phone.trim(), streetAddress);

            // Đồng bộ lại dữ liệu trong session người dùng để UI lập tức cập nhật thông tin mới
            session.setAttribute("fullName", fullname.trim());
            session.setAttribute("customerName", fullname.trim());
            session.setAttribute("phone", phone.trim());
            session.setAttribute("address", streetAddress);

            // Nếu thanh toán qua Cổng MoMo Gateway API v2 thật
            if (isMoMoGateway) {
                long momoAmount = (long) grandTotal;

                // Kiểm tra giới hạn số tiền MoMo (1,000đ - 50,000,000đ)
                if (momoAmount < 1000) {
                    request.setAttribute("errorMessage",
                        "Số tiền thanh toán quá nhỏ. MoMo yêu cầu tối thiểu 1,000đ. Vui lòng thêm sản phẩm vào giỏ hàng.");
                    request.setAttribute("cart", cart);
                    request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                    return;
                }
                if (momoAmount > 50_000_000) {
                    request.setAttribute("errorMessage",
                        "Tổng đơn hàng " + String.format("%,.0f", grandTotal) + "đ vượt giới hạn 50,000,000đ/giao dịch của MoMo. Vui lòng thanh toán bằng Chuyển khoản ngân hàng (VietQR) hoặc COD.");
                    request.setAttribute("cart", cart);
                    request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                    return;
                }

                MoMoService.MoMoResponse momoResp = MoMoService.createPayment(
                        orderCode,
                        momoAmount,
                        "Thanh toan don hang ShopDuck #" + orderCode,
                        null
                );

                if (momoResp != null && momoResp.resultCode == 0 && momoResp.payUrl != null && !momoResp.payUrl.isBlank()) {
                    cleanupCartAfterOrder(session, customerId, isBuyNow, cart);
                    session.setAttribute("lastOrder", order);
                    session.setAttribute("lastOrderDetails", details);

                    // Chuyển hướng người dùng sang Cổng thanh toán MoMo chính thức
                    response.sendRedirect(momoResp.payUrl);
                    return;
                } else {
                    String momoMsg = (momoResp != null && momoResp.message != null) ? momoResp.message : "Không thể kết nối đến cổng MoMo";
                    int momoCode  = (momoResp != null) ? momoResp.resultCode : -1;
                    String hint = "";
                    if (momoCode == 22) {
                        hint = " (Số tiền vượt giới hạn 50,000,000đ/giao dịch của MoMo — hãy chọn COD hoặc Chuyển khoản)";
                    } else if (momoCode == 21) {
                        hint = " (Tài khoản MoMo sandbox chưa đủ số dư thử nghiệm)";
                    }
                    request.setAttribute("errorMessage", "⚠️ MoMo từ chối giao dịch: " + momoMsg + hint);
                    request.setAttribute("cart", cart);
                    request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                    return;
                }
            }


            // Dọn dẹp giỏ hàng đã thanh toán (giữ lại các món chưa chọn)
            cleanupCartAfterOrder(session, customerId, isBuyNow, cart);

            // Lưu đơn hàng vừa tạo để trang thành công hiển thị
            session.setAttribute("lastOrder", order);
            session.setAttribute("lastOrderDetails", details);

            response.sendRedirect(request.getContextPath() + "/order-success?code=" + orderCode);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Không thể hoàn tất đơn hàng: " + e.getMessage());
            request.setAttribute("cart", cart);
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        }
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
