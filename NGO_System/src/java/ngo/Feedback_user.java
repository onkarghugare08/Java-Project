package ngo;

import java.sql.SQLException;
import java.util.regex.Pattern;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Feedback and contact-page messages. Anyone can send one (Submit);
 * only staff can delete them.
 *
 * @author Onkar
 */
public class Feedback_user extends FormServlet {

    private static final Pattern EMAIL = Pattern.compile("[^@\\s]+@[^@\\s]+\\.[^@\\s]+");

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (Auth.isAdmin(session)) {
            return "Admin_Feedback_view.jsp";
        }
        // The contact page and the donor feedback page both post here.
        return Auth.isDonor(session) && !"contact".equals(param(req, "return")) ? "feedback.jsp" : "contact.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        String action = param(req, "btn_save");

        if ("Submit".equals(action)) {
            String form = fallbackPage(req);
            String name = required(param(req, "txt_name"), "your name", 50, form);
            String email = limit(param(req, "txt_email"), "your email", 50, form);
            if (!email.isEmpty() && !EMAIL.matcher(email).matches()) {
                throw new Invalid("That email address doesn't look right. Check it and try again.", form);
            }
            String message = required(param(req, "txt_mes"), "your message", 500, form);
            Db.update(getServletContext(),
                    "insert into feedback(fullname,email,feedback) values(?,?,?)",
                    name, email, message);
            Auth.ok(req, "Thanks, " + name + ". Your message has been sent to the team.");
            return form;
        }

        String list = "Admin_Feedback_view.jsp";
        if ("Delete".equals(action)) {
            if (!Auth.isAdmin(req.getSession(false))) {
                throw denied(fallbackPage(req));
            }
            int id = id(req, "txt_id", list);
            if (changeRow("delete from feedback where s_id=?", true, null, id) == 0) {
                throw new Invalid("That message couldn't be found. It may already be deleted.", list);
            }
            Auth.ok(req, "Message " + id + " deleted.");
            return list;
        }
        throw unknownAction(fallbackPage(req));
    }
}
