package com.shopduck.filter;

import com.shopduck.testutil.ServletTestDoubles.StubFilterChain;
import com.shopduck.testutil.ServletTestDoubles.StubRequest;
import com.shopduck.testutil.ServletTestDoubles.StubResponse;
import com.shopduck.testutil.ServletTestDoubles.StubSession;
import jakarta.servlet.http.HttpServletResponse;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class AdminRoleFilterTest {

    @Test
    void nullRoleFailsClosedAndDoesNotDefaultToAdmin() throws Exception {
        AdminRoleFilter filter = new AdminRoleFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.requestURI = "/admin/employees";
        req.servletPath = "/admin/employees";
        req.session = new StubSession();
        req.session.attrs.put("adminId", 1);
        req.session.attrs.put("adminFullName", "Admin");
        req.session.attrs.put("adminInfoRefreshed", Boolean.TRUE);
        req.session.attrs.put("adminRole", null);

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertFalse(chain.invoked);
        assertTrue(req.session.invalidated);
        assertEquals("/admin/login", resp.redirectTarget);
    }

    @Test
    void unknownRoleReceives403Forbidden() throws Exception {
        AdminRoleFilter filter = new AdminRoleFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.requestURI = "/admin/orders";
        req.servletPath = "/admin/orders";
        req.session = new StubSession();
        req.session.attrs.put("adminId", 99);
        req.session.attrs.put("adminFullName", "Stranger");
        req.session.attrs.put("adminInfoRefreshed", Boolean.TRUE);
        req.session.attrs.put("adminRole", "guest_hacker");

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertFalse(chain.invoked);
        assertEquals(HttpServletResponse.SC_FORBIDDEN, resp.errorStatus);
    }

    @Test
    void pathTraversalViaStaticCssIsBlocked() throws Exception {
        AdminRoleFilter filter = new AdminRoleFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.requestURI = "/admin/css/../products";
        req.servletPath = "/admin/products";

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertFalse(chain.invoked);
        assertEquals(HttpServletResponse.SC_BAD_REQUEST, resp.errorStatus);
    }

    @Test
    void unauthenticatedAdminApiReturns401() throws Exception {
        AdminRoleFilter filter = new AdminRoleFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.requestURI = "/api/admin-notifications";
        req.servletPath = "/api/admin-notifications";
        req.session = null;

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertFalse(chain.invoked);
        assertEquals(HttpServletResponse.SC_UNAUTHORIZED, resp.status);
        assertTrue(resp.bodyText().contains("false"));
    }

    @Test
    void roleAccessMatrixEnforcesSalesAndWarehouseBoundaries() {
        assertTrue(AdminRoleFilter.isRoleAllowed("sales", "/admin/products", "GET", null));
        assertFalse(AdminRoleFilter.isRoleAllowed("sales", "/admin/products", "POST", "delete"));
        assertFalse(AdminRoleFilter.isRoleAllowed("sales", "/admin/employees", "GET", null));

        assertTrue(AdminRoleFilter.isRoleAllowed("warehouse", "/admin/inventory", "POST", null));
        assertFalse(AdminRoleFilter.isRoleAllowed("warehouse", "/admin/products", "POST", "delete"));
        assertFalse(AdminRoleFilter.isRoleAllowed("warehouse", "/admin/orders", "GET", null));

        assertTrue(AdminRoleFilter.isRoleAllowed("admin", "/admin/employees", "POST", "delete"));
    }
}
