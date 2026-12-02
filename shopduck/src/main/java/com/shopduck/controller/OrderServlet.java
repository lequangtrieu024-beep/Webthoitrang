package com.shopduck.controller;

import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.CustomerMessage;
import com.shopduck.model.Order;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.text.NumberFormat;
import java.util.Locale;

@WebServlet("/admin/orders")
public class OrderServlet extends HttpServlet {

    private OrderDAO orderDAO;

    @Override
    public void init() {
        orderDAO = new OrderDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Load orders and statistics for admin view
        request.setAttribute("orders", orderDAO.getAllOrders());
        request.setAttribute("totalOrders", orderDAO.countOrders());
        request.setAttribute("pendingOrders", orderDAO.countByStatus("pending"));
        request.setAttribute("processingOrders", orderDAO.countByStatus("processing"));
        request.setAttribute("shippingOrders", orderDAO.countByStatus("shipping"));
        request.setAttribute("completedOrders", orderDAO.countByStatus("completed"));
        request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
    }

    // =========================================
    // Update order status (AJAX)
    // =========================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        String idParam = request.getParameter("id");
        String status = request.getParameter("status");
        boolean success = false;
        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam);
                if ("delete".equalsIgnoreCase(action) || "delete".equalsIgnoreCase(status)) {
                    success = orderDAO.deleteOrder(id);
                } else if (status != null) {
                    Order oldOrder = orderDAO.getOrderById(id);
                    String reason = request.getParameter("reason");
                    if (reason == null || reason.isBlank()) {
                        reason = "Quản trị viên đã hủy đơn hàng";
                    }
                    if ("cancelled".equalsIgnoreCase(status)) {
                        // Attempt to cancel via DAO which also restores stock
                        if (oldOrder != null && oldOrder.getCustomerId() > 0) {
                            success = orderDAO.cancelOrder(id, oldOrder.getCustomerId(), reason);
                        }
                        if (!success) {
                            success = orderDAO.updateStatus(id, "cancelled");
                        }
                        // Send notification to customer chat
                        if (success && oldOrder != null) {
                            try {
                                CustomerMessageDAO msgDAO = new CustomerMessageDAO();
                                CustomerMessage msg = new CustomerMessage();
                                int cId = oldOrder.getCustomerId();
                                msg.setConversationId("conv_cust_" + cId);
                                msg.setCustomerId(cId > 0 ? cId : null);
                                msg.setCustomerName(oldOrder.getCustomerName());
                                msg.setCustomerEmail(oldOrder.getCustomerEmail());
                                msg.setCustomerPhone(oldOrder.getCustomerPhone());
                                msg.setSenderType("admin");

                                NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
                                String amountStr = oldOrder.getTotalAmount() != null ? nf.format(oldOrder.getTotalAmount()) + "₫" : "";

                                String cancelMsg = "⚠️ [THÔNG BÁO TỪ CỬA HÀNG SHOPDUCK]\n"
                                        + "Đơn hàng #" + oldOrder.getCode() + (amountStr.isEmpty() ? "" : " (" + amountStr + ")")
                                        + " của bạn vừa được Quản trị viên cập nhật trạng thái: [ĐÃ HỦY].\n"
                                        + "Lý do: " + reason + ".\n"
                                        + "Nếu đây là sự nhầm lẫn hoặc bạn cần hỗ trợ khôi phục / đặt lại sản phẩm, bạn vui lòng phản hồi trực tiếp tại khung chat này hoặc liên hệ hotline để ShopDuck hỗ trợ bạn ngay nhé! ❤️";
                                msg.setMessage(cancelMsg);
                                msg.setStatus("unread");
                                msgDAO.addMessage(msg);
                            } catch (Exception ex) {
                                ex.printStackTrace();
                            }
                        }
                    } else if (oldOrder != null && com.shopduck.service.OrderService.isValidTransition(oldOrder.getStatus(), status)) {
                        success = orderDAO.updateStatus(id, status);
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"success\": " + success + "}");
    }
}
