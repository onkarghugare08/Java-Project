package ngo;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import javax.servlet.ServletContext;

/**
 * Opens database connections using the settings in web.xml
 * (context parameters db.url, db.user, db.password).
 *
 * Every setting can be overridden by an environment variable named after it:
 * upper case, dots and camelCase humps turned into underscores
 * (db.url -> DB_URL, admin.passwordHash -> ADMIN_PASSWORD_HASH). Docker uses this.
 *
 * Always use it with try-with-resources so the connection is closed:
 * <pre>
 *   try (Connection cn = Db.open(getServletContext())) { ... }
 * </pre>
 */
public final class Db {

    /**
     * stringtype=unspecified lets PostgreSQL convert text parameters to the
     * column's type (e.g. a phone number string into a bigint column).
     */
    private static final String DEFAULT_URL =
            "jdbc:postgresql://localhost:5432/ngo_system?stringtype=unspecified";

    private Db() {
    }

    public static Connection open(ServletContext ctx) throws SQLException {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException ex) {
            throw new SQLException("PostgreSQL driver missing from WEB-INF/lib (postgresql-42.x.jar)", ex);
        }
        return DriverManager.getConnection(
                setting(ctx, "db.url", DEFAULT_URL),
                setting(ctx, "db.user", "postgres"),
                setting(ctx, "db.password", "postgres"));
    }

    /** Runs an INSERT, UPDATE or DELETE and returns the number of rows changed. */
    public static int update(ServletContext ctx, String sql, Object... params) throws SQLException {
        try (Connection cn = open(ctx);
             PreparedStatement ps = prepare(cn, sql, params)) {
            return ps.executeUpdate();
        }
    }

    /** Prepares a statement and binds the parameters in order. */
    public static PreparedStatement prepare(Connection cn, String sql, Object... params) throws SQLException {
        PreparedStatement ps = cn.prepareStatement(sql);
        for (int i = 0; i < params.length; i++) {
            ps.setObject(i + 1, params[i]);
        }
        return ps;
    }

    /** A setting from the environment (see class comment), else web.xml, else the fallback. */
    public static String setting(ServletContext ctx, String name, String fallback) {
        String value = System.getenv(envName(name));
        if (value == null || value.trim().isEmpty()) {
            value = ctx == null ? null : ctx.getInitParameter(name);
        }
        return value == null || value.trim().isEmpty() ? fallback : value.trim();
    }

    static String envName(String name) {
        return name.replaceAll("([a-z0-9])([A-Z])", "$1_$2").replace('.', '_').toUpperCase(java.util.Locale.ROOT);
    }
}
