package ngo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;
import java.util.regex.Pattern;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Money donations by UPI.
 * <ul>
 *   <li>Pay (donor): records a pledge, then User_payment.jsp shows a link that
 *       opens the donor's UPI app with the NGO's UPI ID (web.xml: ngo.upiId).</li>
 *   <li>Update (staff): marks a pledge received or cancelled once checked
 *       against the bank statement.</li>
 *   <li>Delete (staff).</li>
 * </ul>
 * No money passes through this server; the UPI app handles the payment.
 */
public class Payment_Page extends FormServlet {

    private static final Pattern UPI_ID = Pattern.compile("[A-Za-z0-9._-]{2,256}@[A-Za-z][A-Za-z0-9.-]{1,64}");
    private static final List<String> STATUSES = Arrays.asList("pledged", "received", "cancelled");
    static final int MAX_AMOUNT = 100000;

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return Auth.isAdmin(req.getSession(false)) ? "Admin_Payments_view.jsp" : "User_payment.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        HttpSession session = req.getSession(false);
        String action = param(req, "btn_save");
        if (action.isEmpty()) {
            action = param(req, "txt_submit");
        }

        if ("Pay".equals(action)) {
            String form = "User_payment.jsp";
            String contact = Auth.donorContact(session);
            if (contact == null) {
                throw denied(form);
            }
            int amount = wholeNumber(param(req, "amount"), "the amount", form);
            if (amount > MAX_AMOUNT) {
                throw new Invalid("For gifts above ₹" + MAX_AMOUNT + ", please call us so we can share bank details.", form);
            }
            String payerUpi = limit(param(req, "txt_upi_id"), "your UPI ID", 100, form);
            if (!payerUpi.isEmpty() && !UPI_ID.matcher(payerUpi).matches()) {
                throw new Invalid("That UPI ID doesn't look right. It should look like name@bank.", form);
            }
            Object name = session.getAttribute("name");

            try (Connection cn = Db.open(getServletContext());
                 PreparedStatement ps = cn.prepareStatement(
                         "insert into payment(contact,name,upi_id,amount,status,created_at) values(?,?,?,?,'pledged',now())",
                         new String[] {"s_id"})) {
                ps.setString(1, contact);
                ps.setString(2, name == null ? "" : name.toString());
                ps.setString(3, payerUpi);
                ps.setInt(4, amount);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        return form + "?pledge=" + keys.getLong(1);
                    }
                }
            }
            return form;
        }

        String list = "Admin_Payments_view.jsp";
        if (!Auth.isAdmin(session)) {
            throw denied(fallbackPage(req));
        }
        int id = id(req, "txt_id", list);

        if ("Update".equals(action)) {
            String status = param(req, "txt_status");
            if (!STATUSES.contains(status)) {
                throw new Invalid("Choose pledged, received or cancelled.", list);
            }
            if (changeRow("update payment set status=? where s_id=?", true, null, id, status) == 0) {
                throw new Invalid("That payment couldn't be found. It may have been deleted.", list);
            }
            Auth.ok(req, "Payment " + id + " marked " + status + ".");
            return list;
        }
        if ("Delete".equals(action)) {
            if (changeRow("delete from payment where s_id=?", true, null, id) == 0) {
                throw new Invalid("That payment couldn't be found. It may already be deleted.", list);
            }
            Auth.ok(req, "Payment " + id + " deleted.");
            return list;
        }
        throw unknownAction(list);
    }
}
