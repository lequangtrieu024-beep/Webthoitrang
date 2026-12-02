package com.shopduck.filter;

import com.shopduck.testutil.ServletTestDoubles.StubFilterChain;
import com.shopduck.testutil.ServletTestDoubles.StubRequest;
import com.shopduck.testutil.ServletTestDoubles.StubResponse;
import com.shopduck.testutil.ServletTestDoubles.StubSession;
import jakarta.servlet.http.HttpServletResponse;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class SecurityHeadersAndCsrfFilterTest {

    @Test
    void postWithoutCsrfTokenReturns403AndSetsSecurityHeaders() throws Exception {
        SecurityHeadersAndCsrfFilter filter = new SecurityHeadersAndCsrfFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.method = "POST";
        req.servletPath = "/checkout";
        req.session = new StubSession();
        req.session.attrs.put(SecurityHeadersAndCsrfFilter.CSRF_SESSION_ATTR, "expected-token-123");

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertEquals("nosniff", resp.headers.get("X-Content-Type-Options"));
        assertNotNull(resp.headers.get("Content-Security-Policy"));
        assertEquals(HttpServletResponse.SC_FORBIDDEN, resp.status);
        assertFalse(chain.invoked);
    }

    @Test
    void postWithMatchingHeaderPasses() throws Exception {
        SecurityHeadersAndCsrfFilter filter = new SecurityHeadersAndCsrfFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.method = "POST";
        req.servletPath = "/logout";
        req.session = new StubSession();
        req.session.attrs.put(SecurityHeadersAndCsrfFilter.CSRF_SESSION_ATTR, "expected-token-123");
        req.headers.put("X-CSRF-Token", "expected-token-123");

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertTrue(chain.invoked);
    }

    @Test
    void webhookEndpointIsExemptFromCsrf() throws Exception {
        SecurityHeadersAndCsrfFilter filter = new SecurityHeadersAndCsrfFilter();
        StubRequest req = new StubRequest();
        StubResponse resp = new StubResponse();
        StubFilterChain chain = new StubFilterChain();

        req.method = "POST";
        req.servletPath = "/api/bank-webhook";

        filter.doFilter(req.proxy, resp.proxy, chain.proxy);

        assertTrue(chain.invoked);
    }
}
