package ngo;

import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Food donations. Donors list food (Submit) and fix their own rows;
 * staff can update or delete any row.
 *
 * @author Onkar
 */
public class Food_Listing extends FormServlet {

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return Auth.isAdmin(req.getSession(false)) ? "Admin_Foodlisting_view.jsp" : "food_listing.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        HttpSession session = req.getSession(false);
        boolean admin = Auth.isAdmin(session);
        String contact = Auth.donorContact(session);
        String list = admin ? "Admin_Foodlisting_view.jsp" : "User_Foodlist.jsp";

        switch (param(req, "btn_save")) {
            case "Submit": {
                String form = "food_listing.jsp";
                if (contact == null) {
                    throw denied(form);
                }
                String name = required(param(req, "txt_name"), "your name", 50, form);
                String item = limit(param(req, "txt_food"), "the food", 50, form);
                String type = limit(joined(req, "checkbox"), "the type of food", 50, form);
                int servings = wholeNumber(param(req, "txt_num"), "the number of servings", form);
                String date = date(param(req, "txt_date"), "the date the food is good until", form);
                if (date.compareTo(today()) < 0) {
                    throw new Invalid("That date has already passed. We can only collect food that is still good.", form);
                }
                Db.update(getServletContext(),
                        "insert into food(fullname,item,typefood,qun,expi_date,contact) values(?,?,?,?,?,?)",
                        name, item, type, servings, date, contact);
                Auth.ok(req, "Thank you! Your food is listed. Now choose a time for us to collect it.");
                return "pickup_food.jsp";
            }
            case "Update": {
                int id = id(req, "txt_id", list);
                String name = required(param(req, "txt_name"), "the donor name", 50, list);
                String item = limit(param(req, "txt_food"), "the food", 50, list);
                String type = limit(joined(req, "checkbox"), "the type of food", 50, list);
                int servings = wholeNumber(param(req, "txt_num"), "servings", list);
                String date = date(param(req, "txt_date"), "a valid date (YYYY-MM-DD)", list);
                int changed = changeRow(
                        "update food set fullname=?,item=?,typefood=?,qun=?,expi_date=? where s_id=?",
                        admin, contact, id, name, item, type, servings, date);
                if (changed == 0) {
                    throw new Invalid("That donation couldn't be found. It may have been deleted.", list);
                }
                Auth.ok(req, "Changes to donation " + id + " saved.");
                return list;
            }
            case "Delete": {
                int id = id(req, "txt_id", list);
                if (changeRow("delete from food where s_id=?", admin, contact, id) == 0) {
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
