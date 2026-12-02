package com.shopduck.controller;

import com.shopduck.model.Cart;
import com.shopduck.model.Order;
import com.shopduck.model.Product;
import com.shopduck.testutil.ServletTestDoubles.StubRequest;
import com.shopduck.testutil.ServletTestDoubles.StubResponse;
import com.shopduck.testutil.ServletTestDoubles.StubSession;
import org.junit.jupiter.api.Test;

import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class LogoutAndOrderLookupTest {

    @Test
    void logoutSyncsCartBeforeInvalidatingSession() throws Exception {
        Cart cart = new Cart();
        Product p = new Product();
        p.setId(1);
        p.setPrice(100_000);
        p.setStock(5);
        cart.addItem(p, 1, "M", "Đen");

        boolean[] syncedBeforeInvalidate = {false};
        StubSession session = new StubSession();
        session.attrs.put("customerId", 42);
        session.attrs.put("cart", cart);

        LogoutServlet servlet = new LogoutServlet() {
            @Override
            protected void syncCartToDb(int customerId, Cart c) {
                assertFalse(session.invalidated, "Session must NOT be invalidated before syncing cart");
                assertEquals(42, customerId);
                assertSame(cart, c);
                syncedBeforeInvalidate[0] = true;
            }
        };

        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        req.session = session;
        req.params.put("redirect", "/products");

        servlet.doPost(req.proxy, resp.proxy);

        assertTrue(syncedBeforeInvalidate[0]);
        assertTrue(session.invalidated);
        assertEquals("/products", resp.redirectTarget);
    }

    @Test
    void logoutGetDoesNotInvalidateSession() throws Exception {
        LogoutServlet servlet = new LogoutServlet();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        req.session = new StubSession();
        req.session.attrs.put("customerId", 42);

        servlet.doGet(req.proxy, resp.proxy);

        assertFalse(req.session.invalidated);
        assertEquals("/", resp.redirectTarget);
    }

    @Test
    void logoutBlocksOpenRedirectUrls() {
        assertFalse(LogoutServlet.isSafeInternalRedirect("//evil.com", ""));
        assertFalse(LogoutServlet.isSafeInternalRedirect("/\\evil.com", ""));
        assertFalse(LogoutServlet.isSafeInternalRedirect("https://evil.com/phish", ""));
        assertFalse(LogoutServlet.isSafeInternalRedirect("/products\r\nLocation: http://evil.com", ""));
        assertTrue(LogoutServlet.isSafeInternalRedirect("/products?page=2", ""));
    }

    @Test
    void orderSuccessAuthorizationBlocksIdorAndAllowsOwnerOrSessionCode() {
        Order order = new Order();
        order.setCode("DHABCDEF1234");
        order.setCustomerId(10);

        StubSession otherUserSession = new StubSession();
        otherUserSession.attrs.put("customerId", 99);
        assertFalse(OrderSuccessServlet.isAuthorizedToViewOrder(otherUserSession.proxy, order));
        assertFalse(OrderSuccessServlet.isAuthorizedToViewOrder(null, order));

        StubSession ownerSession = new StubSession();
        ownerSession.attrs.put("customerId", 10);
        assertTrue(OrderSuccessServlet.isAuthorizedToViewOrder(ownerSession.proxy, order));

        StubSession guestCheckoutSession = new StubSession();
        guestCheckoutSession.attrs.put("authorizedOrderCodes", Set.of("DHABCDEF1234"));
        assertTrue(OrderSuccessServlet.isAuthorizedToViewOrder(guestCheckoutSession.proxy, order));
    }

    @Test
    void trackOrderRequiresExactPhoneMatch() {
        assertFalse(TrackOrderServlet.isExactPhoneMatch("4567", "0901234567"));
        assertFalse(TrackOrderServlet.isExactPhoneMatch("", "0901234567"));
        assertFalse(TrackOrderServlet.isExactPhoneMatch("0901234568", "0901234567"));
        assertTrue(TrackOrderServlet.isExactPhoneMatch("0901234567", "0901234567"));
        assertTrue(TrackOrderServlet.isExactPhoneMatch("090-123-4567", "0901234567"));
    }
}
