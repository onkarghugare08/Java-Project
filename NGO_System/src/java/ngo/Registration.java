package ngo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.regex.Pattern;
import javax.servlet.http.HttpServletRequest;

/**
 * Creates a donor account. The password is stored as a salted PBKDF2 hash.
 *
 * @author Onkar
 */
public class Registration extends FormServlet {

    private static final Pattern EMAIL = Pattern.compile("[^@\\s]+@[^@\\s]+\\.[^@\\s]+");
    private static final Pattern MOBILE = Pattern.compile("[6-9][0-9]{9}");
    static final int MIN_PASSWORD = 8;

    @Override
    protected String fallbackPage(HttpServletRequest req) {
        return "User_registration.jsp";
    }

    @Override
    protected String handle(HttpServletRequest req) throws Invalid, SQLException {
        String form = fallbackPage(req);
        if (!"Signup".equals(param(req, "btn_save"))) {
            throw unknownAction(form);
        }

        int regNumber = wholeNumber(param(req, "txt_fnum"), "the registration number", form);
        String owner = required(param(req, "txt_owner"), "your full name", 50, form);
        String org = required(param(req, "txt_name"), "the organisation or household name", 50, form);
        String address = required(param(req, "txt_add"), "your address", 100, form);
        String district = limit(param(req, "txt_dist"), "the district", 50, form);
        String taluka = limit(param(req, "txt_tal"), "the taluka", 50, form);
        String email = required(param(req, "txt_email"), "your email", 50, form).toLowerCase();
        if (!EMAIL.matcher(email).matches()) {
            throw new Invalid("That email address doesn't look right. Check it and try again.", form);
        }
        String phone = param(req, "txt_num");
        if (!MOBILE.matcher(phone).matches()) {
            throw new Invalid("Enter a 10-digit mobile number, without +91 or spaces.", form);
        }
        String password = req.getParameter("txt_password");
        if (password == null || password.length() < MIN_PASSWORD) {
            throw new Invalid("Choose a password of at least " + MIN_PASSWORD + " characters.", form);
        }
        if (password.length() > 100) {
            throw new Invalid("That password is too long. Use 100 characters or fewer.", form);
        }

        try (Connection cn = Db.open(getServletContext());
             PreparedStatement check = Db.prepare(cn,
                     "select count(*) from register where lower(email)=? or phone_number=?", email, phone);
             ResultSet rs = check.executeQuery()) {
            if (rs.next() && rs.getInt(1) > 0) {
                throw new Invalid("An account with that email or mobile number already exists. Sign in instead.", form);
            }
        }

        Db.update(getServletContext(),
                "insert into register(registration_number,owner_name,organization,address,district,taluka,email,phone_number,pass)"
                        + " values(?,?,?,?,?,?,?,?,?)",
                regNumber, owner, org, address, district, taluka, email, phone, Passwords.hash(password));
        Auth.ok(req, "Your account is ready. Sign in with your email and password.");
        return "User_login.jsp";
    }
}
