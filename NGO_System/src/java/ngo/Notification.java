package ngo;

import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Thank-you notes. Donors send them (Submit); staff can edit or delete them.
 *
 * @author Onkar
 */
public class Notification extends FormServlet {

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return Auth.isAdmin(req.getSession(false)) ? "Admin_Notification_view.jsp" : "notification.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        HttpSession session = req.getSession(false);
        String action = param(req, "btn_save");

        if ("Submit".equals(action)) {
            String form = "notification.jsp";
            if (!Auth.isDonor(session)) {
                throw denied(form);
            }
            int regNumber = wholeNumber(param(req, "txt_num"), "the registration number", form);
            String org = limit(param(req, "txt_name"), "the organisation name", 50, form);
            String message = required(param(req, "txt_msg"), "your message", 100, form);
            Db.update(getServletContext(),
                    "insert into notification(regnumber,orgname,message) values(?,?,?)",
                    regNumber, org, message);
            Auth.ok(req, "Thank you. Your note has been passed to the volunteers.");
            return form;
        }

        String list = "Admin_Notification_view.jsp";
        if (!Auth.isAdmin(session)) {
            throw denied(fallbackPage(req));
        }
        int id = id(req, "txt_id", list);

        if ("Update".equals(action)) {
            int regNumber = wholeNumber(param(req, "txt_num"), "the registration number", list);
            String org = limit(param(req, "txt_name"), "the organisation name", 50, list);
            String message = required(param(req, "txt_msg"), "the message", 100, list);
            if (changeRow("update notification set regnumber=?,orgname=?,message=? where s_id=?",
                    true, null, id, regNumber, org, message) == 0) {
                throw new Invalid("That note couldn't be found. It may have been deleted.", list);
            }
            Auth.ok(req, "Note " + id + " updated.");
            return list;
        }
        if ("Delete".equals(action)) {
            if (changeRow("delete from notification where s_id=?", true, null, id) == 0) {
                throw new Invalid("That note couldn't be found. It may already be deleted.", list);
            }
            Auth.ok(req, "Note " + id + " deleted.");
            return list;
        }
        throw unknownAction(list);
    }
}
