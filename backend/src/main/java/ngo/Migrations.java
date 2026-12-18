package ngo;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.output.MigrateResult;

/**
 * Brings the database schema up to date when the app starts, using the Flyway
 * migrations in src/main/resources/db/migration (V1__..., V2__...).
 *
 * Works the same on a laptop and on AWS, where the database is in a private
 * network and can't be set up by hand. Flyway takes a database lock, so several
 * copies starting at once (e.g. on Lambda) are safe.
 *
 * An existing database made before Flyway (tables but no history) is marked as
 * version 1 and then upgraded. Set db.migrate (env DB_MIGRATE) to false to skip.
 */
public class Migrations implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent event) {
        ServletContext ctx = event.getServletContext();
        if ("false".equalsIgnoreCase(Db.setting(ctx, "db.migrate", "true"))) {
            ctx.log("Database migrations skipped (db.migrate=false).");
            return;
        }
        MigrateResult result = Flyway.configure(Migrations.class.getClassLoader())
                .dataSource(Db.setting(ctx, "db.url", Db.DEFAULT_URL),
                            Db.setting(ctx, "db.user", "postgres"),
                            Db.setting(ctx, "db.password", "postgres"))
                .locations("classpath:db/migration")
                .baselineOnMigrate(true)
                .baselineVersion("1")
                .connectRetries(5)
                .load()
                .migrate();
        ctx.log("Database schema at version " + result.targetSchemaVersion
                + " (" + result.migrationsExecuted + " migration(s) applied now).");
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
    }
}
