package com.shopduck.util;

import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;

import static org.junit.jupiter.api.Assertions.*;

class PasswordUtilTest {

    @Test
    void hashPasswordUses600kIterationsAndVerifies() {
        String hashed = PasswordUtil.hashPassword("SecretPass123!");
        assertNotNull(hashed);
        assertTrue(hashed.startsWith("PBKDF2$600000$"));
        assertTrue(PasswordUtil.checkPassword("SecretPass123!", hashed));
        assertFalse(PasswordUtil.checkPassword("WrongPass", hashed));
        assertFalse(PasswordUtil.needsRehash(hashed));
    }

    @Test
    void hashPasswordNeverSkipsInputsThatLookLikeHashes() {
        String fakeHex64 = "a".repeat(64);
        String hashedHex = PasswordUtil.hashPassword(fakeHex64);
        assertNotEquals(fakeHex64, hashedHex);
        assertTrue(hashedHex.startsWith("PBKDF2$600000$"));
        assertTrue(PasswordUtil.checkPassword(fakeHex64, hashedHex));

        String fakePbkdf2Prefix = "PBKDF2$10000$abcd$ef01";
        String hashedPrefix = PasswordUtil.hashPassword(fakePbkdf2Prefix);
        assertNotEquals(fakePbkdf2Prefix, hashedPrefix);
        assertTrue(PasswordUtil.checkPassword(fakePbkdf2Prefix, hashedPrefix));
    }

    @Test
    void checkPasswordRejectsPlaintextAndUnsaltedSha256() throws Exception {
        assertFalse(PasswordUtil.checkPassword("123456", "123456"));

        byte[] sha = MessageDigest.getInstance("SHA-256")
                .digest("123456".getBytes(StandardCharsets.UTF_8));
        String unsaltedHex = HexFormat.of().formatHex(sha);
        assertFalse(PasswordUtil.checkPassword("123456", unsaltedHex));
    }

    @Test
    void legacy10kPbkdf2IsVerifiedAndFlaggedForRehash() {
        // Known PBKDF2$10000 hash from database/shopduck.sql seed
        String legacy10k = "PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b";
        assertTrue(PasswordUtil.isHashed(legacy10k));
        assertTrue(PasswordUtil.needsRehash(legacy10k));
    }
}
