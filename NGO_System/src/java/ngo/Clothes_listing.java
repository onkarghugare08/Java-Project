package ngo;

import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Clothes donations. Donors list clothes (Submit) and fix their own rows;
 * staff can update or delete any row.
 *
 * @author Onkar
 */
public class Clothes_listing extends FormServlet {

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return Auth.isAdmin(req.getSession(false)) ? "Admin_Clothlisting_view.jsp" : "clothlisting.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        HttpSession session = req.getSession(false);
        boolean admin = Auth.isAdmin(session);
        String contact = Auth.donorContact(session);
        String list = admin ? "Admin_Clothlisting_view.jsp" : "User_ClothListing.jsp";

        switch (param(req, "btn_save")) {
            case "Submit": {
                String form = "clothlisting.jsp";
                if (contact == null) {
                    throw denied(form);
                }
                String name = required(param(req, "txt_name"), "your name", 50, form);
                String type = limit(joined(req, "checkbox"), "who the clothes are for", 50, form);
                String item = required(param(req, "txt_item"), "what clothes they are", 50, form);
                String condition = limit(joined(req, "txt_check"), "the condition", 50, form);
                int pieces = wholeNumber(param(req, "txt_qun"), "the number of pieces", form);
                String detail = limit(param(req, "txt_add"), "the details", 100, form);
                Db.update(getServletContext(),
                        "insert into clothes(name,typeclothes,item,condcloth,qun,detail,contact) values(?,?,?,?,?,?,?)",
                        name, type, item, condition, pieces, detail, contact);
                Auth.ok(req, "Thank you! Your clothes are listed. Now choose a time for us to collect them.");
                return "clothes_pickup.jsp";
            }
            case "Update": {
                int id = id(req, "txt_id", list);
                String name = required(param(req, "txt_name"), "the donor name", 50, list);
                String type = limit(joined(req, "checkbox"), "who the clothes are for", 50, list);
                String item = required(param(req, "txt_item"), "the clothes", 50, list);
                String condition = limit(joined(req, "txt_check"), "the condition", 50, list);
                int pieces = wholeNumber(param(req, "txt_qun"), "pieces", list);
                String detail = limit(param(req, "txt_add"), "the details", 100, list);
                int changed = changeRow(
                        "update clothes set name=?,typeclothes=?,item=?,condcloth=?,qun=?,detail=? where s_id=?",
                        admin, contact, id, name, type, item, condition, pieces, detail);
                if (changed == 0) {
                    throw new Invalid("That donation couldn't be found. It may have been deleted.", list);
                }
                Auth.ok(req, "Changes to donation " + id + " saved.");
                return list;
            }
            case "Delete": {
                int id = id(req, "txt_id", list);
                if (changeRow("delete from clothes where s_id=?", admin, contact, id) == 0) {
                    throw new Invalid("That donation couldn't be found. It may already be deleted.", list);
                }
                Auth.ok(req, "Donation " + id + " deleted.");
                return list;
            }
            default:
                throw unknownAction(list);
        }
    }
}
