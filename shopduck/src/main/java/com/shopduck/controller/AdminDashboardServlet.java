package com.shopduck.controller;

import com.shopduck.dao.DashboardDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;
import java.util.Map;

@WebServlet({"/admin/index", "/admin"})
public class AdminDashboardServlet extends HttpServlet {

    private DashboardDAO dashboardDAO;

    @Override
    public void init() {
        dashboardDAO = new DashboardDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // =========================================
        // KHOẢNG THỜI GIAN
        // =========================================
        Calendar cal = Calendar.getInstance();
        String defaultToDate = new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime());

        cal.set(Calendar.DAY_OF_MONTH, 1);
        String defaultFromDate = new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime());

        String fromDateParam = request.getParameter("fromDate");
        String toDateParam = request.getParameter("toDate");

        String fromDate = (fromDateParam != null && !fromDateParam.isBlank()) ? fromDateParam : defaultFromDate;
        String toDate = (toDateParam != null && !toDateParam.isBlank()) ? toDateParam : defaultToDate;

        // 1. Doanh thu & Đơn hàng tổng
        double totalRevenue = dashboardDAO.getTotalRevenue();
        int totalOrders = dashboardDAO.getTotalOrders();
        int newOrders = dashboardDAO.getNewOrders();
        int totalProducts = dashboardDAO.getTotalProducts();
        int totalCustomers = dashboardDAO.getTotalCustomers();
        int newCustomers = dashboardDAO.getNewCustomers();

        // 2. Đơn hàng theo trạng thái
        int completedOrders = dashboardDAO.getOrderCountByStatusInRange("completed", fromDate, toDate);
        int shippingOrders = dashboardDAO.getOrderCountByStatusInRange("shipping", fromDate, toDate);
        int pendingOrders = dashboardDAO.getOrderCountByStatusInRange("pending", fromDate, toDate);
        int processingOrders = dashboardDAO.getOrderCountByStatusInRange("processing", fromDate, toDate);
        int returningOrders = dashboardDAO.getOrderCountByStatusInRange("returning", fromDate, toDate);
        int returnedOrders = dashboardDAO.getOrderCountByStatusInRange("returned", fromDate, toDate);
        int cancelledOrders = dashboardDAO.getOrderCountByStatusInRange("cancelled", fromDate, toDate);
        int totalItemsSold = dashboardDAO.getTotalItemsSold(fromDate, toDate);
        double rangeRevenue = dashboardDAO.getRangeRevenue(fromDate, toDate);

        // 3. Phân loại danh mục
        int totalCategories = dashboardDAO.getTotalCategories();
        int parentCategoriesCount = dashboardDAO.getParentCategoriesCount();
        int childCategoriesCount = dashboardDAO.getChildCategoriesCount();

        // 4. Nhà cung cấp
        int totalSuppliers = dashboardDAO.getTotalSuppliers();
        int activeSuppliers = dashboardDAO.getActiveSuppliersCount();

        // 5. Tồn kho & Cảnh báo kho hàng
        int lowStockCount = dashboardDAO.getLowStockProductsCount();
        int outOfStockCount = dashboardDAO.getOutOfStockProductsCount();
        List<Object[]> lowStockProducts = dashboardDAO.getTopLowStockProducts(6);

        // 6. Đánh giá sản phẩm
        int totalReviews = dashboardDAO.getTotalReviews();
        double avgRating = dashboardDAO.getAverageRating();

        // 7. Tin nhắn khách hàng
        int totalMessages = dashboardDAO.getTotalMessages();
        int unreadMessages = dashboardDAO.getUnreadMessagesCount();

        // 8. Mã giảm giá
        int totalCoupons = dashboardDAO.getTotalCoupons();
        int activeCoupons = dashboardDAO.getActiveCouponsCount();

        // 9. Tài khoản ngân hàng & Nhân sự
        int totalBankAccounts = dashboardDAO.getTotalBankAccounts();
        int totalEmployees = dashboardDAO.getTotalEmployees();

        // 10. Doanh thu theo phương thức thanh toán
        Map<String, Double> revenueByPayment = dashboardDAO.getRevenueByPaymentMethod();

        // 11. Đơn hàng gần đây & Top sản phẩm bán chạy
        List<Object[]> recentOrders = dashboardDAO.getRecentOrders();
        List<Object[]> topSellingProducts = dashboardDAO.getTopSellingProducts(5);

        // =========================================
        // TRUYỀN DỮ LIỆU SANG JSP
        // =========================================
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("newOrders", newOrders);
        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("totalCustomers", totalCustomers);
        request.setAttribute("newCustomers", newCustomers);

        request.setAttribute("completedOrders", completedOrders);
        request.setAttribute("shippingOrders", shippingOrders);
        request.setAttribute("pendingOrders", pendingOrders);
        request.setAttribute("processingOrders", processingOrders);
        request.setAttribute("returningOrders", returningOrders);
        request.setAttribute("returnedOrders", returnedOrders);
        request.setAttribute("cancelledOrders", cancelledOrders);
        request.setAttribute("totalItemsSold", totalItemsSold);
        request.setAttribute("rangeRevenue", rangeRevenue);

        request.setAttribute("totalCategories", totalCategories);
        request.setAttribute("parentCategoriesCount", parentCategoriesCount);
        request.setAttribute("childCategoriesCount", childCategoriesCount);

        request.setAttribute("totalSuppliers", totalSuppliers);
        request.setAttribute("activeSuppliers", activeSuppliers);

        request.setAttribute("lowStockCount", lowStockCount);
        request.setAttribute("outOfStockCount", outOfStockCount);
        request.setAttribute("lowStockProducts", lowStockProducts);

        request.setAttribute("totalReviews", totalReviews);
        request.setAttribute("avgRating", avgRating);

        request.setAttribute("totalMessages", totalMessages);
        request.setAttribute("unreadMessages", unreadMessages);

        request.setAttribute("totalCoupons", totalCoupons);
        request.setAttribute("activeCoupons", activeCoupons);

        request.setAttribute("totalBankAccounts", totalBankAccounts);
        request.setAttribute("totalEmployees", totalEmployees);

        request.setAttribute("revenueByPayment", revenueByPayment);
        request.setAttribute("recentOrders", recentOrders);
        request.setAttribute("topSellingProducts", topSellingProducts);

        request.setAttribute("fromDateValue", fromDate);
        request.setAttribute("toDateValue", toDate);

        request.getRequestDispatcher("/admin/index.jsp").forward(request, response);
    }
}
