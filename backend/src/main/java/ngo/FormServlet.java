package ngo;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Base class for the form-handling servlets. Subclasses implement
 * {@link #handle}; this class turns validation problems and database
 * errors into a message on the page the person is sent back to.
 */
public abstract class FormServlet extends HttpServlet {

    private static final Pattern DATE = Pattern.compile("\\d{4}-\\d{2}-\\d{2}");
    private static final Pattern TIME = Pattern.compile("\\d{2}:\\d{2}(:\\d{2})?");
    private static final Pattern WHOLE_NUMBER = Pattern.compile("\\d{1,9}");

    /** Thrown for input the person can fix; the message is shown to them. */
    protected static class Invalid extends Exception {
        private static final long serialVersionUID = 1L;
        final String page;

        Invalid(String message, String page) {
            super(message);
            this.page = page;
        }
    }

    /**
     * Does the work for one POST and returns the page to send the person to.
     * Set the success message with {@link Auth#ok}.
     */
    protected abstract String handle(HttpServletRequest req) throws Invalid, SQLException;

    /** The page to return to if something goes wrong before handle() picks one. */
    protected abstract String fallbackPage(HttpServletRequest req);

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String page;
        try {
            page = handle(req);
        } catch (Invalid ex) {
            Auth.error(req, ex.getMessage());
            page = ex.page;
        } catch (SQLException ex) {
            log("Database error in " + getClass().getSimpleName(), ex);
            Auth.error(req, "Something went wrong saving that. Please try again, or call us if it keeps happening.");
            page = fallbackPage(req);
        }
        resp.sendRedirect(req.getContextPath() + "/" + page);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/" + fallbackPage(req));
    }

    // ------------------------------------------------------------ helpers

    /**
     * Updates or deletes one row by id. Staff may change any row; a donor only
     * rows whose contact matches their own. {@code sql} must end with
     * "where s_id=?". Returns the number of rows changed (0 = not found / not theirs).
     */
    protected int changeRow(String sql, boolean admin, String contact, int id, Object... values)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        for (Object v : values) {
            params.add(v);
        }
        params.add(id);
        if (!admin) {
            if (contact == null) {
                return 0;
            }
            sql = sql + " and contact=?";
            params.add(contact);
        }
        return Db.update(getServletContext(), sql, params.toArray());
    }

    protected static String today() {
        return new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
    }

    /** A trimmed parameter, never null. */
    protected static String param(HttpServletRequest req, String name) {
        String value = req.getParameter(name);
        return value == null ? "" : value.trim();
    }

    /** All ticked values of a checkbox group, joined as "Veg, Packed". */
    protected static String joined(HttpServletRequest req, String name) {
        String[] values = req.getParameterValues(name);
        if (values == null) {
            return "";
        }
        List<String> parts = new ArrayList<>();
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) {
                parts.add(v.trim());
            }
        }
        return String.join(", ", parts);
    }

    protected static String required(String value, String label, int maxLength, String page) throws Invalid {
        if (value.isEmpty()) {
            throw new Invalid("Please fill in " + label + ".", page);
        }
        return limit(value, label, maxLength, page);
    }

    protected static String limit(String value, String label, int maxLength, String page) throws Invalid {
        if (value.length() > maxLength) {
            throw new Invalid(capitalise(label) + " can be at most " + maxLength + " characters.", page);
        }
        return value;
    }

    protected static int wholeNumber(String value, String label, String page) throws Invalid {
        if (!WHOLE_NUMBER.matcher(value).matches() || Integer.parseInt(value) <= 0) {
            throw new Invalid(capitalise(label) + " must be a number above zero.", page);
        }
        return Integer.parseInt(value);
    }

    protected static String date(String value, String label, String page) throws Invalid {
        if (!DATE.matcher(value).matches()) {
            throw new Invalid("Please choose " + label + ".", page);
        }
        return value;
    }

    protected static String time(String value, String label, String page) throws Invalid {
        if (!TIME.matcher(value).matches()) {
            throw new Invalid("Please choose " + label + ".", page);
        }
        return value.substring(0, 5);
    }

    protected static int id(HttpServletRequest req, String name, String page) throws Invalid {
        String value = param(req, name);
        if (!WHOLE_NUMBER.matcher(value).matches()) {
            throw new Invalid("That record couldn't be found. Refresh the page and try again.", page);
        }
        return Integer.parseInt(value);
    }

    protected static Invalid denied(String page) {
        return new Invalid("You don't have permission to do that.", page);
    }

    protected static Invalid unknownAction(String page) {
        return new Invalid("That action isn't recognised.", page);
    }

    private static String capitalise(String s) {
        return s.isEmpty() ? s : Character.toUpperCase(s.charAt(0)) + s.substring(1);
    }
}
