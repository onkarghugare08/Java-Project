package ngo;

import java.security.MessageDigest;
import java.security.SecureRandom;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Session helpers shared by the servlets, the AuthFilter and the JSP pages:
 * who is signed in, flash messages, and the CSRF token.
 */
public final class Auth {

    public static final String ROLE = "role";
    public static final String ADMIN = "admin";
    public static final String DONOR = "donor";

    public static final String CSRF = "csrf";
    public static final String FLASH = "flash";
    public static final String FLASH_KIND = "flashKind";

    private static final SecureRandom RANDOM = new SecureRandom();

    private Auth() {
    }

    public static String role(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object role = session.getAttribute(ROLE);
        return role == null ? null : role.toString();
    }

    public static boolean isAdmin(HttpSession session) {
        return ADMIN.equals(role(session));
    }

    public static boolean isDonor(HttpSession session) {
        return DONOR.equals(role(session));
    }

    /** The signed-in donor's phone number, which links them to their donations. */
    public static String donorContact(HttpSession session) {
        if (!isDonor(session)) {
            return null;
        }
        Object contact = session.getAttribute("contact");
        return contact == null ? null : contact.toString();
    }

    /** Starts a fresh session after sign-in so an old session id can't be reused. */
    public static HttpSession startSession(HttpServletRequest req, String role) {
        HttpSession old = req.getSession(false);
        if (old != null) {
            old.invalidate();
        }
        HttpSession session = req.getSession(true);
        session.setAttribute(ROLE, role);
        return session;
    }

    // ----------------------------------------------------------------- flash

    public static void flash(HttpSession session, String kind, String message) {
        session.setAttribute(FLASH_KIND, kind);
        session.setAttribute(FLASH, message);
    }

    public static void ok(HttpServletRequest req, String message) {
        flash(req.getSession(true), "ok", message);
    }

    public static void error(HttpServletRequest req, String message) {
        flash(req.getSession(true), "error", message);
    }

    // ------------------------------------------------------------------ CSRF

    /** Returns the session's CSRF token, creating one if needed. */
    public static String csrfToken(HttpSession session) {
        Object token = session.getAttribute(CSRF);
        if (token == null) {
            byte[] bytes = new byte[24];
            RANDOM.nextBytes(bytes);
            token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
            session.setAttribute(CSRF, token);
        }
        return token.toString();
    }

    public static boolean csrfValid(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return false;
        }
        Object expected = session.getAttribute(CSRF);
        String sent = req.getParameter(CSRF);
        return expected != null && sent != null
                && MessageDigest.isEqual(expected.toString().getBytes(StandardCharsets.UTF_8),
                                         sent.getBytes(StandardCharsets.UTF_8));
    }
}
