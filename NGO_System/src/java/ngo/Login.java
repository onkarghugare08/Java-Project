package ngo;

import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;

/**
 * Staff sign-in. The staff email and password hash are set in web.xml
 * (context parameters admin.email and admin.passwordHash).
 * Make a new hash with:  java -cp build/web/WEB-INF/classes ngo.Passwords "new password"
 *
 * @author Onkar
 */
public class Login extends FormServlet {

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return "login.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        String form = fallbackPage(req);
        if (!"Login".equals(param(req, "btn_save"))) {
            throw unknownAction(form);
        }
        String adminEmail = Db.setting(getServletContext(), "admin.email", "");
        String adminHash = Db.setting(getServletContext(), "admin.passwordHash", "");
        if (adminEmail.isEmpty() || !Passwords.isHash(adminHash)) {
            log("Staff sign-in is not configured: set admin.email and admin.passwordHash in web.xml.");
            throw new Invalid("Staff sign-in isn't set up yet. Ask whoever runs the server to configure it.", form);
        }

        String email = param(req, "txt_email").toLowerCase();
        String password = req.getParameter("txt_pass");
        boolean emailOk = MessageDigest.isEqual(email.getBytes(StandardCharsets.UTF_8),
                adminEmail.toLowerCase().getBytes(StandardCharsets.UTF_8));
        boolean passwordOk = Passwords.verify(password, adminHash);
        if (!emailOk || !passwordOk) {
            throw new Invalid("That email and password don't match. Check them and try again.", form);
        }

        Auth.startSession(req, Auth.ADMIN);
        Auth.ok(req, "Signed in as staff.");
        return "Admin_Foodlisting_view.jsp";
    }
}
