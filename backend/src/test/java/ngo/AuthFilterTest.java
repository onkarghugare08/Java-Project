package ngo;

import static org.mockito.Mockito.*;

import java.net.URL;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class AuthFilterTest {

    private AuthFilter filter;
    private HttpServletResponse resp;
    private FilterChain chain;

    @BeforeEach
    void setUp() throws Exception {
        ServletContext ctx = mock(ServletContext.class);
        // Every page "exists" except /missing.jsp.
        when(ctx.getResource(anyString())).thenReturn(new URL("file:/page"));
        when(ctx.getResource("/missing.jsp")).thenReturn(null);
        FilterConfig config = mock(FilterConfig.class);
        when(config.getServletContext()).thenReturn(ctx);
        filter = new AuthFilter();
        filter.init(config);
        resp = mock(HttpServletResponse.class);
        chain = mock(FilterChain.class);
    }

    private HttpServletRequest request(String method, String path, HttpSession session) {
        HttpSession created = session == null ? AuthTest.session() : session;
        HttpServletRequest req = mock(HttpServletRequest.class);
        when(req.getMethod()).thenReturn(method);
        when(req.getServletPath()).thenReturn(path);
        when(req.getContextPath()).thenReturn("");
        when(req.getSession(false)).thenReturn(session);
        when(req.getSession(true)).thenReturn(created);
        return req;
    }

    private static HttpSession signedIn(String role) {
        HttpSession s = AuthTest.session();
        s.setAttribute(Auth.ROLE, role);
        return s;
    }

    @Test
    void securityHeadersOnEveryResponse() throws Exception {
        filter.doFilter(request("GET", "/index.jsp", null), resp, chain);
        verify(resp).setHeader("X-Content-Type-Options", "nosniff");
        verify(resp).setHeader("X-Frame-Options", "DENY");
        verify(resp).setHeader("Referrer-Policy", "same-origin");
    }

    @Test
    void publicPagesAreOpen() throws Exception {
        for (String path : new String[] {"/", "/index.jsp", "/login.jsp", "/User_login.jsp", "/contact.jsp", "/health.txt"}) {
            HttpServletRequest req = request("GET", path, null);
            filter.doFilter(req, resp, chain);
            verify(chain).doFilter(req, resp);
        }
        verify(resp, never()).sendRedirect(anyString());
    }

    @Test
    void healthCheckDoesNotCreateASession() throws Exception {
        HttpServletRequest req = request("GET", "/health.txt", null);
        filter.doFilter(req, resp, chain);
        verify(chain).doFilter(req, resp);
        verify(req, never()).getSession(true);
        verify(req, never()).getSession();
    }

    @Test
    void missingPagesFallThroughToNotFound() throws Exception {
        HttpServletRequest req = request("GET", "/missing.jsp", null);
        filter.doFilter(req, resp, chain);
        verify(chain).doFilter(req, resp);
    }

    @Test
    void staffPageWithoutSignInGoesToStaffLogin() throws Exception {
        filter.doFilter(request("GET", "/Admin_Foodlisting_view.jsp", null), resp, chain);
        verify(resp).sendRedirect("/login.jsp");
        verifyNoInteractions(chain);
    }

    @Test
    void donorCannotOpenStaffPages() throws Exception {
        filter.doFilter(request("GET", "/Admin_Payments_view.jsp", signedIn(Auth.DONOR)), resp, chain);
        verify(resp).sendRedirect("/login.jsp");
        verifyNoInteractions(chain);
    }

    @Test
    void donorPageWithoutSignInGoesToDonorLogin() throws Exception {
        filter.doFilter(request("GET", "/food_listing.jsp", null), resp, chain);
        verify(resp).sendRedirect("/User_login.jsp");
        verifyNoInteractions(chain);
    }

    @Test
    void staffOpeningADonorPageIsSentToTheirDashboard() throws Exception {
        filter.doFilter(request("GET", "/food_listing.jsp", signedIn(Auth.ADMIN)), resp, chain);
        verify(resp).sendRedirect("/Admin_Foodlisting_view.jsp");
        verifyNoInteractions(chain);
    }

    @Test
    void signedInPagesAreAllowedAndNotCached() throws Exception {
        HttpServletRequest staff = request("GET", "/Admin_Foodlisting_view.jsp", signedIn(Auth.ADMIN));
        filter.doFilter(staff, resp, chain);
        verify(chain).doFilter(staff, resp);

        HttpServletRequest donor = request("GET", "/food_listing.jsp", signedIn(Auth.DONOR));
        filter.doFilter(donor, resp, chain);
        verify(chain).doFilter(donor, resp);
        verify(resp, times(2)).setHeader("Cache-Control", "no-store");
    }

    @Test
    void postWithoutCsrfTokenIsRejected() throws Exception {
        HttpServletRequest req = request("POST", "/Login", AuthTest.session());
        filter.doFilter(req, resp, chain);
        verify(resp).sendRedirect("/login.jsp");
        verifyNoInteractions(chain);
    }

    @Test
    void postWithValidCsrfTokenIsAllowed() throws Exception {
        HttpSession s = AuthTest.session();
        String token = Auth.csrfToken(s);
        HttpServletRequest req = request("POST", "/Login", s);
        when(req.getParameter(Auth.CSRF)).thenReturn(token);
        filter.doFilter(req, resp, chain);
        verify(chain).doFilter(req, resp);
    }

    // ---- AWS: only requests that came through CloudFront (secret header) are served ----

    private AuthFilter filterWithOriginSecret(String secret) throws Exception {
        ServletContext ctx = mock(ServletContext.class);
        when(ctx.getResource(anyString())).thenReturn(new URL("file:/page"));
        when(ctx.getInitParameter("ngo.originSecret")).thenReturn(secret);
        FilterConfig config = mock(FilterConfig.class);
        when(config.getServletContext()).thenReturn(ctx);
        AuthFilter f = new AuthFilter();
        f.init(config);
        return f;
    }

    @Test
    void withOriginSecretRequestsWithoutTheHeaderAreForbidden() throws Exception {
        AuthFilter f = filterWithOriginSecret("s3cret-value");
        HttpServletRequest direct = request("GET", "/index.jsp", null);
        f.doFilter(direct, resp, chain);
        verify(resp).sendError(HttpServletResponse.SC_FORBIDDEN);
        verifyNoInteractions(chain);
    }

    @Test
    void withOriginSecretAWrongHeaderIsForbidden() throws Exception {
        AuthFilter f = filterWithOriginSecret("s3cret-value");
        HttpServletRequest req = request("GET", "/index.jsp", null);
        when(req.getHeader(AuthFilter.ORIGIN_HEADER)).thenReturn("guess");
        f.doFilter(req, resp, chain);
        verify(resp).sendError(HttpServletResponse.SC_FORBIDDEN);
        verifyNoInteractions(chain);
    }

    @Test
    void withOriginSecretTheRightHeaderIsServed() throws Exception {
        AuthFilter f = filterWithOriginSecret("s3cret-value");
        HttpServletRequest req = request("GET", "/index.jsp", null);
        when(req.getHeader(AuthFilter.ORIGIN_HEADER)).thenReturn("s3cret-value");
        f.doFilter(req, resp, chain);
        verify(chain).doFilter(req, resp);
    }

    @Test
    void withOriginSecretTheHealthCheckStillWorks() throws Exception {
        AuthFilter f = filterWithOriginSecret("s3cret-value");
        HttpServletRequest req = request("GET", "/health.txt", null);
        f.doFilter(req, resp, chain);
        verify(chain).doFilter(req, resp);
    }
}
