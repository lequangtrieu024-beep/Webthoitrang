package com.shopduck.testutil;

import jakarta.servlet.FilterChain;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.ByteArrayInputStream;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.lang.reflect.Proxy;
import java.util.HashMap;
import java.util.Map;

/**
 * Test doubles nhẹ cho Jakarta Servlet API dựa trên java.lang.reflect.Proxy,
 * không phụ thuộc ByteBuddy self-attach trên JDK mới.
 */
public final class ServletTestDoubles {

    private ServletTestDoubles() {
    }

    public static final class StubSession {
        public final Map<String, Object> attrs = new HashMap<>();
        public boolean invalidated = false;
        public final HttpSession proxy = (HttpSession) Proxy.newProxyInstance(
                HttpSession.class.getClassLoader(),
                new Class<?>[]{HttpSession.class},
                (p, method, args) -> switch (method.getName()) {
                    case "getAttribute" -> attrs.get(args[0]);
                    case "setAttribute" -> {
                        attrs.put((String) args[0], args[1]);
                        yield null;
                    }
                    case "removeAttribute" -> {
                        attrs.remove(args[0]);
                        yield null;
                    }
                    case "invalidate" -> {
                        invalidated = true;
                        attrs.clear();
                        yield null;
                    }
                    case "getId" -> "test-session-id";
                    default -> defaultReturn(method.getReturnType());
                }
        );
    }

    public static final class StubRequest {
        public String method = "GET";
        public String contextPath = "";
        public String requestURI = "/";
        public String servletPath = "/";
        public String pathInfo = null;
        public String remoteAddr = "127.0.0.1";
        public final Map<String, String> params = new HashMap<>();
        public final Map<String, String> headers = new HashMap<>();
        public final Map<String, Object> attrs = new HashMap<>();
        public StubSession session = null;
        public Cookie[] cookies = new Cookie[0];

        public final HttpServletRequest proxy = (HttpServletRequest) Proxy.newProxyInstance(
                HttpServletRequest.class.getClassLoader(),
                new Class<?>[]{HttpServletRequest.class},
                (p, m, args) -> switch (m.getName()) {
                    case "getMethod" -> method;
                    case "getContextPath" -> contextPath;
                    case "getRequestURI" -> requestURI;
                    case "getServletPath" -> servletPath;
                    case "getPathInfo" -> pathInfo;
                    case "getRemoteAddr" -> remoteAddr;
                    case "getParameter" -> params.get(args[0]);
                    case "getHeader" -> headers.get(args[0]);
                    case "getCookies" -> cookies;
                    case "getAttribute" -> attrs.get(args[0]);
                    case "setAttribute" -> {
                        attrs.put((String) args[0], args[1]);
                        yield null;
                    }
                    case "getSession" -> {
                        boolean create = args == null || args.length == 0 || (Boolean) args[0];
                        if (session == null && create) {
                            session = new StubSession();
                        }
                        yield session != null ? session.proxy : null;
                    }
                    default -> defaultReturn(m.getReturnType());
                }
        );
    }

    public static final class StubResponse {
        public int status = 200;
        public Integer errorStatus = null;
        public String errorMessage = null;
        public String redirectTarget = null;
        public final Map<String, String> headers = new HashMap<>();
        public final StringWriter body = new StringWriter();
        private final PrintWriter writer = new PrintWriter(body);

        public final HttpServletResponse proxy = (HttpServletResponse) Proxy.newProxyInstance(
                HttpServletResponse.class.getClassLoader(),
                new Class<?>[]{HttpServletResponse.class},
                (p, m, args) -> switch (m.getName()) {
                    case "setStatus" -> {
                        status = (Integer) args[0];
                        yield null;
                    }
                    case "getStatus" -> status;
                    case "sendError" -> {
                        errorStatus = (Integer) args[0];
                        status = errorStatus;
                        if (args.length > 1) {
                            errorMessage = (String) args[1];
                        }
                        yield null;
                    }
                    case "sendRedirect" -> {
                        redirectTarget = (String) args[0];
                        status = 302;
                        yield null;
                    }
                    case "setHeader", "addHeader" -> {
                        headers.put((String) args[0], (String) args[1]);
                        yield null;
                    }
                    case "getWriter" -> writer;
                    default -> defaultReturn(m.getReturnType());
                }
        );

        public String bodyText() {
            writer.flush();
            return body.toString();
        }
    }

    public static final class StubFilterChain {
        public boolean invoked = false;
        public final FilterChain proxy = (req, res) -> invoked = true;
    }

    public static Part stubPart(String fileName, long reportedSize, byte[] bytes) {
        return (Part) Proxy.newProxyInstance(
                Part.class.getClassLoader(),
                new Class<?>[]{Part.class},
                (p, m, args) -> switch (m.getName()) {
                    case "getSubmittedFileName" -> fileName;
                    case "getSize" -> reportedSize;
                    case "getInputStream" -> new ByteArrayInputStream(bytes != null ? bytes : new byte[0]);
                    case "getHeader" -> "content-disposition".equalsIgnoreCase((String) args[0])
                            ? "form-data; name=\"file\"; filename=\"" + fileName + "\""
                            : null;
                    default -> defaultReturn(m.getReturnType());
                }
        );
    }

    private static Object defaultReturn(Class<?> type) {
        if (type == boolean.class) return false;
        if (type == int.class) return 0;
        if (type == long.class) return 0L;
        if (type == double.class) return 0.0;
        return null;
    }
}
