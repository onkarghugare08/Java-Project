package ngo;

import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Shared logic for booking food and clothes pickups. Donors book (Donate);
 * only staff can reschedule (Update) or cancel (Delete).
 */
public abstract class PickupServlet extends FormServlet {

    /** pickup_food or pickup_clothes */
    protected abstract String table();

    /** The donor's booking form. */
    protected abstract String formPage();

    /** The staff list page. */
    protected abstract String adminPage();

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return Auth.isAdmin(req.getSession(false)) ? adminPage() : formPage();
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        HttpSession session = req.getSession(false);
        String action = param(req, "btn_save");

        if ("Donate".equals(action)) {
            String form = formPage();
            String contact = Auth.donorContact(session);
            if (contact == null) {
                throw denied(form);
            }
            String name = required(param(req, "txt_name"), "your name", 50, form);
            String date = date(param(req, "txt_date"), "a pickup date", form);
            if (date.compareTo(today()) < 0) {
                throw new Invalid("That date has already passed. Please choose today or a later day.", form);
            }
            String time = time(param(req, "txt_time"), "a pickup time", form);
            String address = required(param(req, "txt_address"), "the pickup address", 100, form);
            Db.update(getServletContext(),
                    "insert into " + table() + "(fullname,dat,tim,address,contact) values(?,?,?,?,?)",
                    name, date, time, address, contact);
            Auth.ok(req, "Pickup booked for " + date + " at " + time + ". Please keep it packed and ready.");
            return form;
        }

        String list = adminPage();
        if (!Auth.isAdmin(session)) {
            throw denied(fallbackPage(req));
        }
        // Older pages sent the id as txt_num; accept both.
        String idParam = param(req, "txt_id").isEmpty() ? "txt_num" : "txt_id";
        int id = id(req, idParam, list);

        if ("Update".equals(action)) {
            String name = required(param(req, "txt_name"), "the donor name", 50, list);
            String date = date(param(req, "txt_date"), "a valid date (YYYY-MM-DD)", list);
            String time = time(param(req, "txt_time"), "a valid time (HH:MM)", list);
            String address = required(param(req, "txt_address"), "the address", 100, list);
            if (changeRow("update " + table() + " set fullname=?,dat=?,tim=?,address=? where s_id=?",
                    true, null, id, name, date, time, address) == 0) {
                throw new Invalid("That pickup couldn't be found. It may have been deleted.", list);
            }
            Auth.ok(req, "Pickup " + id + " updated.");
            return list;
        }
        if ("Delete".equals(action)) {
            if (changeRow("delete from " + table() + " where s_id=?", true, null, id) == 0) {
                throw new Invalid("That pickup couldn't be found. It may already be deleted.", list);
            }
            Auth.ok(req, "Pickup " + id + " deleted.");
            return list;
        }
        throw unknownAction(list);
    }
}
