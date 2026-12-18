package ngo;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import javax.servlet.ServletContext;
import org.junit.jupiter.api.Test;

class DbTest {

    @Test
    void settingNamesMapToEnvironmentVariables() {
        assertEquals("DB_URL", Db.envName("db.url"));
        assertEquals("DB_PASSWORD", Db.envName("db.password"));
        assertEquals("ADMIN_PASSWORD_HASH", Db.envName("admin.passwordHash"));
        assertEquals("NGO_UPI_ID", Db.envName("ngo.upiId"));
        assertEquals("NGO_PAYMENT_DEMO", Db.envName("ngo.paymentDemo"));
    }

    @Test
    void webXmlValueIsUsedAndTrimmed() {
        ServletContext ctx = mock(ServletContext.class);
        when(ctx.getInitParameter("test.onlyInWebXml")).thenReturn("  value  ");
        assertEquals("value", Db.setting(ctx, "test.onlyInWebXml", "fallback"));
    }

    @Test
    void blankOrMissingValueFallsBack() {
        ServletContext ctx = mock(ServletContext.class);
        when(ctx.getInitParameter("test.blank")).thenReturn("   ");
        assertEquals("fallback", Db.setting(ctx, "test.blank", "fallback"));
        assertEquals("fallback", Db.setting(ctx, "test.missing", "fallback"));
        assertEquals("fallback", Db.setting(null, "test.missing", "fallback"));
    }

    @Test
    void environmentVariableWinsOverWebXml() {
        // PATH exists in every environment, so "path" must come from it, not web.xml.
        ServletContext ctx = mock(ServletContext.class);
        when(ctx.getInitParameter("path")).thenReturn("from-web-xml");
        assertEquals(System.getenv("PATH").trim(), Db.setting(ctx, "path", "fallback"));
    }
}
