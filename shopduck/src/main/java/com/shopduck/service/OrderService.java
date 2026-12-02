package com.shopduck.service;

import com.shopduck.config.DBConnection;
import com.shopduck.dao.CustomerDAO;
import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Cart;
import com.shopduck.model.CartItem;
import com.shopduck.model.Coupon;
import com.shopduck.model.Customer;
import com.shopduck.model.CustomerMessage;
import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;
import com.shopduck.service.WalletService.InsufficientFundsException;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Savepoint;
import java.sql.Statement;
import java.text.NumberFormat;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Service điều phối nghiệp vụ Đặt hàng, Máy trạng thái đơn hàng và Hủy/Hoàn tiền.
 */
public class OrderService {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private static final String ORDER_CODE_ALPHABET = "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ";
    private static final int ORDER_CODE_RANDOM_LEN = 10;

    private static final BigDecimal FREE_SHIPPING_THRESHOLD = new BigDecimal("500000");
    private static final BigDecimal STANDARD_SHIPPING_FEE = new BigDecimal("30000");

    private static final Map<String, Set<String>> VALID_TRANSITIONS = Map.of(
            "pending", Set.of("processing", "shipping", "cancelled"),
            "processing", Set.of("shipping", "completed", "cancelled"),
            "shipping", Set.of("completed"),
            "completed", Set.of("returning"),
            "returning", Set.of("returned"),
            "returned", Set.of(),
            "cancelled", Set.of()
    );

    private final OrderDAO orderDAO = new OrderDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final WalletService walletService = new WalletService();

    public static class CheckoutValidationException extends Exception {
        public CheckoutValidationException(String message) {
            super(message);
        }
    }

    public static class CheckoutCommand {
        public int customerId;
        public String fullName;
        public String email;
        public String phone;
        public String streetAddress;
        public String fullShippingAddress;
        public String paymentMethod;
        public boolean linkedWalletPay;
        public String couponCode;
        public Cart cart;
    }

    public static class CheckoutResult {
        public Order order;
        public List<OrderDetail> details;
        public BigDecimal grandTotal;
        public BigDecimal newWalletBalance;
    }

    public static class CancelOrderResult {
        public boolean success;
        public String message;
        public boolean isWalletRefund;
        public boolean isQrRefund;
        public String formattedAmount;
        public String orderCode;
        public String customerName;
        public String adminMessage;
        public double newWalletBalance = -1.0;
    }

    public static boolean isValidTransition(String fromStatus, String toStatus) {
        if (fromStatus == null || toStatus == null) {
            return false;
        }
        String from = fromStatus.trim().toLowerCase(Locale.ROOT);
        String to = toStatus.trim().toLowerCase(Locale.ROOT);
        if (from.equals(to)) {
            return true;
        }
        Set<String> allowed = VALID_TRANSITIONS.get(from);
        return allowed != null && allowed.contains(to);
    }

    public static String generateSecureOrderCode() {
        StringBuilder sb = new StringBuilder("DH");
        for (int i = 0; i < ORDER_CODE_RANDOM_LEN; i++) {
            sb.append(ORDER_CODE_ALPHABET.charAt(SECURE_RANDOM.nextInt(ORDER_CODE_ALPHABET.length())));
        }
        return sb.toString();
    }

    /**
     * Đặt hàng nguyên tử trong MỘT JDBC Transaction duy nhất:
     * 1. Đọc lại giá & tồn kho từ DB (FOR UPDATE), bỏ qua giá từ session.
     * 2. Tính subtotal, phí ship, giảm giá coupon bằng BigDecimal và tăng used_count nguyên tử.
     * 3. Nếu thanh toán bằng Ví liên kết: trừ ví & ghi sổ cái TRONG CÙNG transaction.
     * 4. Trừ tồn kho, tạo orders + order_details, cập nhật địa chỉ khách hàng và commit.
     */
    public CheckoutResult placeOrderAtomic(CheckoutCommand cmd)
            throws CheckoutValidationException, InsufficientFundsException, SQLException {
        if (cmd == null || cmd.cart == null || cmd.cart.isEmpty()) {
            throw new CheckoutValidationException("Giỏ hàng trống.");
        }

        List<CartItem> sortedItems = new ArrayList<>(cmd.cart.getItems());
        sortedItems.sort(Comparator.comparingInt(ci -> ci.getProduct() != null ? ci.getProduct().getId() : 0));

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Đọc lại giá & tồn kho thật từ DB, khóa dòng sản phẩm (FOR UPDATE)
            String selectProdSql = "SELECT id, name, price, quantity FROM products WHERE id = ? FOR UPDATE";
            String updateStockSql = """
                UPDATE products
                SET quantity = quantity - ?,
                    status = CASE
                        WHEN (quantity - ?) <= 0 THEN 'out_of_stock'
                        WHEN (quantity - ?) <= 10 THEN 'low_stock'
                        ELSE 'active'
                    END
                WHERE id = ? AND quantity >= ?
            """;

            BigDecimal subtotal = BigDecimal.ZERO;
            List<OrderDetail> details = new ArrayList<>();

            for (CartItem ci : sortedItems) {
                if (ci.getProduct() == null || ci.getQuantity() <= 0) {
                    throw new CheckoutValidationException("Sản phẩm trong giỏ hàng không hợp lệ.");
                }
                int productId = ci.getProduct().getId();
                int qty = ci.getQuantity();
                String dbName;
                BigDecimal dbPrice;
                int currentStock;

                try (PreparedStatement psProd = conn.prepareStatement(selectProdSql)) {
                    psProd.setInt(1, productId);
                    try (ResultSet rs = psProd.executeQuery()) {
                        if (!rs.next()) {
                            throw new CheckoutValidationException("Một sản phẩm trong giỏ hàng không còn tồn tại.");
                        }
                        dbName = rs.getString("name");
                        BigDecimal rawPrice = rs.getBigDecimal("price");
                        if (rawPrice == null || rawPrice.compareTo(BigDecimal.ZERO) <= 0) {
                            throw new CheckoutValidationException("Giá sản phẩm không hợp lệ.");
                        }
                        dbPrice = rawPrice.setScale(0, RoundingMode.HALF_UP);
                        currentStock = rs.getInt("quantity");
                    }
                }

                if (currentStock < qty) {
                    throw new CheckoutValidationException("Sản phẩm \"" + dbName + "\" không đủ tồn kho (còn " + currentStock + ").");
                }

                try (PreparedStatement psStock = conn.prepareStatement(updateStockSql)) {
                    psStock.setInt(1, qty);
                    psStock.setInt(2, qty);
                    psStock.setInt(3, qty);
                    psStock.setInt(4, productId);
                    psStock.setInt(5, qty);
                    int updated = psStock.executeUpdate();
                    if (updated <= 0) {
                        throw new CheckoutValidationException("Sản phẩm \"" + dbName + "\" vừa hết hàng.");
                    }
                }

                BigDecimal lineSubtotal = dbPrice.multiply(BigDecimal.valueOf(qty));
                subtotal = subtotal.add(lineSubtotal);

                OrderDetail d = new OrderDetail();
                d.setProductId(productId);
                d.setProductName(dbName);
                d.setSize(ci.getSize() != null && !ci.getSize().isBlank() ? ci.getSize().trim() : "M");
                d.setColor(ci.getColor() != null && !ci.getColor().isBlank() ? ci.getColor().trim() : "Mặc định");
                d.setQuantity(qty);
                d.setPrice(dbPrice);
                d.setSubtotal(lineSubtotal);
                details.add(d);
            }

            // 2. Phí giao hàng bằng BigDecimal
            BigDecimal shippingFee = subtotal.compareTo(FREE_SHIPPING_THRESHOLD) >= 0
                    ? BigDecimal.ZERO
                    : STANDARD_SHIPPING_FEE;

            // 3. Kiểm tra & khóa lượt dùng mã giảm giá trong cùng transaction
            BigDecimal discountAmount = BigDecimal.ZERO;
            String appliedCouponCode = null;
            if (cmd.couponCode != null && !cmd.couponCode.isBlank()) {
                Coupon coupon = lockAndValidateCoupon(conn, cmd.couponCode.trim(), subtotal);
                if (coupon != null) {
                    discountAmount = coupon.calculateDiscount(subtotal);
                    String incCouponSql = """
                        UPDATE coupons
                        SET used_count = used_count + 1
                        WHERE id = ? AND is_active = 1 AND (usage_limit = 0 OR used_count < usage_limit)
                    """;
                    try (PreparedStatement psCoupon = conn.prepareStatement(incCouponSql)) {
                        psCoupon.setInt(1, coupon.getId());
                        if (psCoupon.executeUpdate() <= 0) {
                            throw new CheckoutValidationException("Mã giảm giá vừa hết lượt sử dụng.");
                        }
                    }
                    appliedCouponCode = coupon.getCode();
                }
            }

            BigDecimal grandTotal = subtotal.add(shippingFee).subtract(discountAmount);
            if (grandTotal.compareTo(BigDecimal.ZERO) < 0) {
                grandTotal = BigDecimal.ZERO;
            }
            grandTotal = grandTotal.setScale(0, RoundingMode.HALF_UP);

            // 4. Tạo đơn hàng với mã SecureRandom (thử lại nếu trùng)
            String initialStatus = (cmd.linkedWalletPay && grandTotal.compareTo(BigDecimal.ZERO) <= 0)
                    ? "processing" : "pending";
            String orderCode = null;
            int orderId = 0;

            String insertOrderSql = """
                INSERT INTO orders (code, customer_id, total_amount, status, payment_method, shipping_address, coupon_code, discount_amount, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
            """;

            for (int attempt = 0; attempt < 5; attempt++) {
                String candidateCode = generateSecureOrderCode();
                Savepoint sp = conn.setSavepoint("order_code_attempt");
                try (PreparedStatement psOrder = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                    psOrder.setString(1, candidateCode);
                    psOrder.setInt(2, cmd.customerId);
                    psOrder.setBigDecimal(3, grandTotal);
                    psOrder.setString(4, initialStatus);
                    psOrder.setString(5, cmd.paymentMethod);
                    psOrder.setString(6, cmd.fullShippingAddress);
                    psOrder.setString(7, appliedCouponCode);
                    psOrder.setBigDecimal(8, discountAmount);
                    psOrder.executeUpdate();
                    try (ResultSet rsKeys = psOrder.getGeneratedKeys()) {
                        if (rsKeys.next()) {
                            orderId = rsKeys.getInt(1);
                            orderCode = candidateCode;
                            conn.releaseSavepoint(sp);
                            break;
                        }
                    }
                } catch (SQLIntegrityConstraintViolationException dupCode) {
                    conn.rollback(sp);
                }
            }

            if (orderId <= 0 || orderCode == null) {
                throw new SQLException("Không thể tạo mã đơn hàng duy nhất.");
            }

            // 5. Chèn chi tiết đơn hàng
            String insertDetailSql = """
                INSERT INTO order_details (order_id, product_id, quantity, size, color, price, subtotal)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """;
            try (PreparedStatement psDetail = conn.prepareStatement(insertDetailSql)) {
                for (OrderDetail d : details) {
                    psDetail.setInt(1, orderId);
                    psDetail.setInt(2, d.getProductId());
                    psDetail.setInt(3, d.getQuantity());
                    psDetail.setString(4, d.getSize());
                    psDetail.setString(5, d.getColor());
                    psDetail.setBigDecimal(6, d.getPrice());
                    psDetail.setBigDecimal(7, d.getSubtotal());
                    psDetail.addBatch();
                }
                psDetail.executeBatch();
            }

            // 6. Nếu thanh toán bằng Ví liên kết: trừ ví & ghi sổ cái TRONG CÙNG TRANSACTION
            BigDecimal newWalletBalance = null;
            String finalStatus = initialStatus;
            if (cmd.linkedWalletPay && grandTotal.compareTo(BigDecimal.ZERO) > 0) {
                newWalletBalance = walletService.debitInTransaction(conn, cmd.customerId, grandTotal, orderCode);
                try (PreparedStatement psPaid = conn.prepareStatement("UPDATE orders SET status = 'processing' WHERE id = ?")) {
                    psPaid.setInt(1, orderId);
                    psPaid.executeUpdate();
                }
                finalStatus = "processing";
            }

            // 7. Cập nhật thông tin giao hàng mới nhất của khách hàng
            String updateCustSql = """
                UPDATE customers
                SET full_name = COALESCE(NULLIF(?, ''), full_name),
                    phone = COALESCE(NULLIF(?, ''), phone),
                    address = COALESCE(NULLIF(?, ''), address)
                WHERE id = ?
            """;
            try (PreparedStatement psCust = conn.prepareStatement(updateCustSql)) {
                psCust.setString(1, cmd.fullName != null ? cmd.fullName.trim() : "");
                psCust.setString(2, cmd.phone != null ? cmd.phone.trim() : "");
                psCust.setString(3, cmd.streetAddress != null ? cmd.streetAddress.trim() : "");
                psCust.setInt(4, cmd.customerId);
                psCust.executeUpdate();
            }

            conn.commit();

            Order order = new Order();
            order.setId(orderId);
            order.setCode(orderCode);
            order.setCustomerId(cmd.customerId);
            order.setCustomerName(cmd.fullName != null ? cmd.fullName.trim() : "");
            order.setCustomerEmail(cmd.email != null ? cmd.email.trim() : "");
            order.setCustomerPhone(cmd.phone != null ? cmd.phone.trim() : "");
            order.setShippingAddress(cmd.fullShippingAddress);
            order.setPaymentMethod(cmd.paymentMethod);
            order.setStatus(finalStatus);
            order.setTotalAmount(grandTotal);
            order.setCouponCode(appliedCouponCode);
            order.setDiscountAmount(discountAmount);

            CheckoutResult result = new CheckoutResult();
            result.order = order;
            result.details = details;
            result.grandTotal = grandTotal;
            result.newWalletBalance = newWalletBalance;
            return result;

        } catch (CheckoutValidationException | InsufficientFundsException e) {
            rollbackQuietly(conn);
            throw e;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    /**
     * Hủy đơn hàng của khách hàng + hoàn tiền ví / tạo thông báo hoàn tiền QR.
     */
    public CancelOrderResult cancelCustomerOrder(int customerId, Order order, String rawReason) {
        CancelOrderResult res = new CancelOrderResult();
        if (order == null || order.getCustomerId() != customerId) {
            res.success = false;
            res.message = "Đơn hàng không tồn tại hoặc không thuộc về bạn!";
            return res;
        }

        String currentStatus = order.getStatus() != null ? order.getStatus().toLowerCase(Locale.ROOT) : "";
        if ("shipping".equals(currentStatus)) {
            res.success = false;
            res.message = "Đơn hàng đang trong quá trình vận chuyển (Chờ giao hàng), không thể hủy!";
            return res;
        }
        if (!"pending".equals(currentStatus) && !"processing".equals(currentStatus)) {
            res.success = false;
            res.message = "Chỉ có thể hủy đơn hàng khi đơn hàng chưa vận chuyển (Chờ xác nhận hoặc Chờ lấy hàng)!";
            return res;
        }

        String reason = (rawReason == null || rawReason.isBlank()) ? "Khách hàng đổi ý / muốn hủy đơn" : rawReason.trim();
        String payment = order.getPaymentMethod() != null ? order.getPaymentMethod().toUpperCase(Locale.ROOT) : "COD";
        boolean wasActuallyPaid = "processing".equals(currentStatus);
        boolean paidViaInternalWallet = wasActuallyPaid && walletService.hasWalletPaymentForOrder(customerId, order.getCode());
        boolean paidViaExternalGateway = wasActuallyPaid && !paidViaInternalWallet && !"COD".equalsIgnoreCase(payment);

        String reasonRecord;
        if (paidViaInternalWallet) {
            reasonRecord = "HỦY ĐƠN (Đã TT qua Ví liên kết) - ĐÃ HOÀN VÀO SỔ CÁI VÍ: " + reason;
        } else if (paidViaExternalGateway) {
            reasonRecord = "HỦY ĐƠN (Đã TT qua " + payment + ") - CẦN HOÀN TIỀN: " + reason;
        } else if ("COD".equalsIgnoreCase(payment)) {
            reasonRecord = "Hủy đơn COD: " + reason;
        } else {
            reasonRecord = "Hủy đơn chưa thanh toán (" + payment + "): " + reason;
        }

        boolean ok = orderDAO.cancelOrder(order.getId(), customerId, reasonRecord);
        if (!ok) {
            res.success = false;
            res.message = "Không thể hủy đơn hàng. Vui lòng thử lại sau!";
            return res;
        }

        res.success = true;
        res.orderCode = order.getCode();
        Customer customer = customerDAO.getCustomerById(customerId);
        String cName = (customer != null && customer.getFullName() != null && !customer.getFullName().isBlank())
                ? customer.getFullName() : "Quý khách";
        String cPhone = customer != null ? customer.getPhone() : null;
        String cEmail = customer != null ? customer.getEmail() : null;
        res.customerName = cName;

        if (paidViaInternalWallet) {
            double refundAmount = order.getTotalAmount() != null ? order.getTotalAmount().doubleValue() : 0.0;
            res.newWalletBalance = walletService.refundOrderToWallet(customerId, order.getCode());
            NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
            String formattedAmount = nf.format(refundAmount) + "₫";
            res.isWalletRefund = true;
            res.formattedAmount = formattedAmount;
            res.message = "Hủy đơn hàng thành công! Số tiền " + formattedAmount + " đã được hoàn vào Ví của bạn.";

            NotificationService.addRefundNotification(
                    order.getCode(), order.getTotalAmount(), cName, cPhone,
                    "Ví liên kết (Đã hoàn tự động " + formattedAmount + " vào Ví)", reason);

            String adminAutoMsg = "Chào " + cName + " ạ! Em là Quản trị viên ShopDuck.\n"
                    + "Hệ thống ghi nhận bạn vừa hủy đơn hàng #" + order.getCode() + " (thanh toán qua Ví liên kết).\n"
                    + "Toàn bộ số tiền " + formattedAmount + " đã được hoàn trực tiếp vào Ví của bạn.\n"
                    + "Bạn có thể kiểm tra lại số dư Ví trong tài khoản bất kỳ lúc nào nhé! Cảm ơn bạn rất nhiều ạ ❤️";
            sendAdminAutoMessage(customerId, cName, cEmail, cPhone, adminAutoMsg);
        } else if (paidViaExternalGateway) {
            res.isQrRefund = true;
            NotificationService.addRefundNotification(
                    order.getCode(), order.getTotalAmount(), cName, cPhone, payment, reason);

            String paymentLabel = ("BANK".equalsIgnoreCase(payment) || "VIETQR".equalsIgnoreCase(payment))
                    ? "mã QR VietQR"
                    : ("VNPAY".equalsIgnoreCase(payment) ? "cổng VNPAY QR" : "mã QR (" + payment + ")");

            String adminAutoMsg = "Chào " + cName + " ạ! Em là Quản trị viên ShopDuck.\n"
                    + "Hệ thống ghi nhận bạn vừa hủy đơn hàng #" + order.getCode() + " (đã thanh toán qua " + paymentLabel + ").\n"
                    + "Để Shop có thể hoàn tiền đơn hàng này nhanh nhất, bạn vui lòng gửi lại hình ảnh mã QR hoặc Số tài khoản ngân hàng (Tên ngân hàng, Số TK, Tên chủ tài khoản) vào đây giúp Shop nhé!\n"
                    + "Cảm ơn bạn rất nhiều ạ ❤️";
            res.adminMessage = adminAutoMsg;
            res.message = "Hủy đơn hàng thành công! Quản trị viên ShopDuck đã gửi lời nhắn yêu cầu mã QR hoàn tiền đến bạn.";
            sendAdminAutoMessage(customerId, cName, cEmail, cPhone, adminAutoMsg);
        } else {
            res.message = "Hủy đơn hàng thành công! Số lượng sản phẩm đã được tự động hoàn lại kho.";
        }
        return res;
    }

    private void sendAdminAutoMessage(int customerId, String cName, String cEmail, String cPhone, String text) {
        try {
            CustomerMessage autoMsg = new CustomerMessage();
            autoMsg.setConversationId("conv_cust_" + customerId);
            autoMsg.setCustomerId(customerId);
            autoMsg.setCustomerName(cName);
            autoMsg.setCustomerEmail(cEmail);
            autoMsg.setCustomerPhone(cPhone);
            autoMsg.setSenderType("admin");
            autoMsg.setMessage(text);
            autoMsg.setStatus("unread");
            new CustomerMessageDAO().addMessage(autoMsg);
        } catch (Exception ignored) {
        }
    }

    private Coupon lockAndValidateCoupon(Connection conn, String code, BigDecimal subtotal) throws SQLException {
        String sql = "SELECT * FROM coupons WHERE UPPER(code) = UPPER(?) FOR UPDATE";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Coupon c = new Coupon();
                c.setId(rs.getInt("id"));
                c.setCode(rs.getString("code"));
                c.setDiscountType(rs.getString("discount_type"));
                c.setDiscountValue(rs.getDouble("discount_value"));
                c.setMinOrderAmount(rs.getDouble("min_order_amount"));
                c.setMaxDiscountAmount(rs.getDouble("max_discount_amount"));
                c.setUsageLimit(rs.getInt("usage_limit"));
                c.setUsedCount(rs.getInt("used_count"));
                c.setStartDate(rs.getTimestamp("start_date"));
                c.setEndDate(rs.getTimestamp("end_date"));
                c.setActive(rs.getInt("is_active") == 1);
                if (c.isValid() && c.getValidationMessage(subtotal.doubleValue()) == null) {
                    return c;
                }
                return null;
            }
        }
    }

    private static void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private static void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException ignored) {
            }
        }
    }
}
