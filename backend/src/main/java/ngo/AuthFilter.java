package ngo;

import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Guards every request:
 * <ul>
 *   <li>public pages and assets are open to everyone;</li>
 *   <li>Admin_* pages and the payment admin need a staff sign-in;</li>
 *   <li>servlets used by both staff and donors need either sign-in
 *       (each servlet then checks what that person may change);</li>
 *   <li>everything else is a donor page and needs a donor sign-in.</li>
 * </ul>
 * It also checks the CSRF token on every POST and sets basic security headers.
 */
public class AuthFilter implements Filter {

    private static final Set<String> PUBLIC = new HashSet<>(Arrays.asList(
            "", "/", "/index.jsp", "/index.html", "/about.html", "/contact.jsp",
            "/login.jsp", "/User_login.jsp", "/registration.jsp", "/User_registration.jsp",
            "/logout.jsp", "/validation.js", "/error.jsp", "/health.txt",
            "/Login", "/UserLogin", "/Registration", "/Feedback_user"));

    /** Servlets that staff and donors both post to; they check permissions per action. */
    private static final Set<String> SHARED = new HashSet<>(Arrays.asList(
            "/Food_Listing", "/Clothes_listing", "/Pickup_food", "/Pickup_clothes",
            "/Notification", "/Payment_Page"));

    private javax.servlet.ServletContext context;

    @Override
    public void init(FilterConfig config) {
        context = config.getServletContext();
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");

        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("X-Frame-Options", "DENY");
        resp.setHeader("Referrer-Policy", "same-origin");

        String path = req.getServletPath();
        HttpSession session = req.getSession(false);

        // Reject forged form posts (no valid token from one of our own pages).
        if ("POST".equalsIgnoreCase(req.getMethod()) && !Auth.csrfValid(req)) {
            Auth.error(req, "That form had expired. Please try again.");
            resp.sendRedirect(req.getContextPath() + "/" + backTo(path));
            return;
        }

        if (PUBLIC.contains(path) || path.startsWith("/assets/") || isMissingPage(path)) {
            // Missing pages fall through so the server shows its "not found" page.
            chain.doFilter(request, response);
            return;
        }

        boolean needsAdmin = path.startsWith("/Admin_");
        boolean shared = SHARED.contains(path);
        boolean allowed = needsAdmin ? Auth.isAdmin(session)
                : shared ? (Auth.isAdmin(session) || Auth.isDonor(session))
                : Auth.isDonor(session);

        if (allowed) {
            if (path.endsWith(".jsp")) {
                // Signed-in pages show personal data: don't let the browser cache them.
                resp.setHeader("Cache-Control", "no-store");
            }
            chain.doFilter(request, response);
            return;
        }

        boolean staffSignedIn = Auth.isAdmin(session);
        if (!needsAdmin && staffSignedIn) {
            // Staff opened a donor-only page.
            resp.sendRedirect(req.getContextPath() + "/Admin_Foodlisting_view.jsp");
            return;
        }
        Auth.error(req, "Please sign in to continue.");
        resp.sendRedirect(req.getContextPath() + (needsAdmin ? "/login.jsp" : "/User_login.jsp"));
    }

    /** True for a path that is neither a servlet nor a file in the app. */
    private boolean isMissingPage(String path) {
        if (SHARED.contains(path) || context == null) {
            return false;
        }
        try {
            return context.getResource(path) == null;
        } catch (java.net.MalformedURLException ex) {
            return true;
        }
    }

    /** Where to send someone whose form post was rejected. */
    private static String backTo(String path) {
        switch (path) {
            case "/Login": return "login.jsp";
            case "/UserLogin": return "User_login.jsp";
            case "/Registration": return "User_registration.jsp";
            case "/Feedback_user": return "contact.jsp";
            default: return "index.jsp";
        }
    }

    @Override
    public void destroy() {
    }
}
