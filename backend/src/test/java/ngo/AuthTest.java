package ngo;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import java.util.HashMap;
import java.util.Map;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import org.junit.jupiter.api.Test;

class AuthTest {

    /** A mock session that really stores attributes. */
    static HttpSession session() {
        Map<String, Object> attrs = new HashMap<>();
        HttpSession s = mock(HttpSession.class);
        doAnswer(i -> attrs.put(i.getArgument(0), i.getArgument(1))).when(s).setAttribute(anyString(), any());
        when(s.getAttribute(anyString())).thenAnswer(i -> attrs.get(i.<String>getArgument(0)));
        return s;
    }

    static HttpServletRequest post(HttpSession session, String csrf) {
        HttpSession created = session == null ? session() : session;
        HttpServletRequest req = mock(HttpServletRequest.class);
        when(req.getSession(false)).thenReturn(session);
        when(req.getSession(true)).thenReturn(created);
        when(req.getParameter(Auth.CSRF)).thenReturn(csrf);
        return req;
    }

    @Test
    void csrfTokenIsStableWithinASession() {
        HttpSession s = session();
        String token = Auth.csrfToken(s);
        assertTrue(token.length() >= 32);
        assertEquals(token, Auth.csrfToken(s));
    }

    @Test
    void sessionsGetDifferentCsrfTokens() {
        assertNotEquals(Auth.csrfToken(session()), Auth.csrfToken(session()));
    }

    @Test
    void csrfAcceptsOnlyTheSessionsOwnToken() {
        HttpSession s = session();
        String token = Auth.csrfToken(s);
        assertTrue(Auth.csrfValid(post(s, token)));
        assertFalse(Auth.csrfValid(post(s, token + "x")));
        assertFalse(Auth.csrfValid(post(s, null)));
        assertFalse(Auth.csrfValid(post(null, token)), "no session");
        assertFalse(Auth.csrfValid(post(session(), token)), "token from another session");
    }

    @Test
    void rolesComeFromTheSession() {
        HttpSession admin = session();
        admin.setAttribute(Auth.ROLE, Auth.ADMIN);
        HttpSession donor = session();
        donor.setAttribute(Auth.ROLE, Auth.DONOR);
        donor.setAttribute("contact", "9876543210");

        assertTrue(Auth.isAdmin(admin));
        assertFalse(Auth.isDonor(admin));
        assertTrue(Auth.isDonor(donor));
        assertFalse(Auth.isAdmin(donor));
        assertFalse(Auth.isAdmin(null));
        assertEquals("9876543210", Auth.donorContact(donor));
        assertNull(Auth.donorContact(admin), "staff have no donor contact");
    }

    @Test
    void signInReplacesTheOldSession() {
        HttpSession old = session();
        HttpSession fresh = session();
        HttpServletRequest req = mock(HttpServletRequest.class);
        when(req.getSession(false)).thenReturn(old);
        when(req.getSession(true)).thenReturn(fresh);

        assertSame(fresh, Auth.startSession(req, Auth.DONOR));
        verify(old).invalidate();
        assertTrue(Auth.isDonor(fresh));
    }
}
