package ngo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Donor sign-in. Accounts made before passwords were hashed still work:
 * their password is checked as plain text once, then replaced with a hash.
 *
 * @author Onkar
 */
public class UserLogin extends FormServlet {

    private static final String FAILED = "That email and password don't match. Check them and try again.";

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return "User_login.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        String form = fallbackPage(req);
        if (!"Login".equals(param(req, "btn_save"))) {
            throw unknownAction(form);
        }
        String email = param(req, "txt_email").toLowerCase();
        String password = req.getParameter("txt_pass");
        if (email.isEmpty() || password == null || password.isEmpty()) {
            throw new Invalid("Enter your email and password.", form);
        }

        try (Connection cn = Db.open(getServletContext());
             PreparedStatement ps = Db.prepare(cn,
                     "select s_id,owner_name,address,phone_number,pass from register where lower(email)=?", email);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) {
                // Do the same work as a real check so timing doesn't reveal which emails exist.
                Passwords.verify(password, Passwords.hash("not-a-real-password"));
                throw new Invalid(FAILED, form);
            }
            String stored = rs.getString("pass");
            boolean ok = Passwords.verify(password, stored);
            if (!ok && Passwords.legacyMatches(password, stored)) {
                ok = true;
                upgradePassword(cn, rs.getInt("s_id"), password);
            }
            if (!ok) {
                throw new Invalid(FAILED, form);
            }

            HttpSession session = Auth.startSession(req, Auth.DONOR);
            session.setAttribute("name", rs.getString("owner_name"));
            session.setAttribute("address", rs.getString("address"));
            session.setAttribute("contact", rs.getString("phone_number"));
            Auth.ok(req, "Welcome back, " + rs.getString("owner_name") + ".");
            return "food_listing.jsp";
        }
    }

    /** Replaces an old plain-text password with a hash. Never blocks sign-in. */
    private void upgradePassword(Connection cn, int id, String password) {
        try (PreparedStatement ps = Db.prepare(cn, "update register set pass=? where s_id=?",
                Passwords.hash(password), id)) {
            ps.executeUpdate();
        } catch (SQLException ex) {
            log("Couldn't upgrade password for register.s_id=" + id
                    + ". Check that register.pass is varchar(255) (see database/init/01-schema.sql).", ex);
        }
    }
}
