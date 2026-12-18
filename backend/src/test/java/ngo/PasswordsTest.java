package ngo;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.Test;

class PasswordsTest {

    @Test
    void hashIsInTheStoredFormat() {
        String hash = Passwords.hash("secret123");
        assertTrue(hash.matches("pbkdf2\\$120000\\$[A-Za-z0-9+/=]+\\$[A-Za-z0-9+/=]+"), hash);
        assertTrue(Passwords.isHash(hash));
    }

    @Test
    void correctPasswordVerifies() {
        String hash = Passwords.hash("secret123");
        assertTrue(Passwords.verify("secret123", hash));
    }

    @Test
    void wrongPasswordIsRejected() {
        String hash = Passwords.hash("secret123");
        assertFalse(Passwords.verify("secret124", hash));
        assertFalse(Passwords.verify("", hash));
        assertFalse(Passwords.verify(null, hash));
    }

    @Test
    void samePasswordGetsADifferentSaltEachTime() {
        assertNotEquals(Passwords.hash("secret123"), Passwords.hash("secret123"));
    }

    @Test
    void demoStaffHashFromWebXmlMatches1234() {
        String demo = "pbkdf2$120000$Sa2Ilmu9kNh79rl55SY7gA==$iCWVcQ/obh9852yIya3r9qytjkkpjj8r4CGhFJo38sY=";
        assertTrue(Passwords.verify("1234", demo));
    }

    @Test
    void malformedHashesAreRejectedNotThrown() {
        assertFalse(Passwords.verify("x", null));
        assertFalse(Passwords.verify("x", "plain-text"));
        assertFalse(Passwords.verify("x", "pbkdf2$abc$def"));
        assertFalse(Passwords.verify("x", "pbkdf2$notanumber$AAAA$AAAA"));
        assertFalse(Passwords.verify("x", "pbkdf2$1000$!!notbase64!!$AAAA"));
    }

    @Test
    void legacyPlainPasswordsCompareOnlyWhenNotHashed() {
        assertTrue(Passwords.legacyMatches("old", "old"));
        assertFalse(Passwords.legacyMatches("old", "OLD"));
        assertFalse(Passwords.legacyMatches(null, "old"));
        // A hash must never be accepted as a plain-text password.
        String hash = Passwords.hash("x");
        assertFalse(Passwords.legacyMatches(hash, hash));
    }
}
