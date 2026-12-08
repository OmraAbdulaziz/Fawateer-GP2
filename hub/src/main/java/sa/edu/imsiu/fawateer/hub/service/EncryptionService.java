package sa.edu.imsiu.fawateer.hub.service;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.util.Base64;

import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.stereotype.Service;

/**
 * Encrypts sensitive item names with the customer's own key, so Fawateer's server stores them but cannot read them.
 * Format, mirrored by the app in Dart: AES-256-GCM, Base64(12-byte IV + ciphertext + 16-byte tag), UTF-8 text.
 */
@Service
public class EncryptionService {

    private static final int IV_LENGTH = 12;          // bytes, the standard size for GCM
    private static final int TAG_LENGTH_BITS = 128;   // 16-byte tag: detects any change to the data

    private final SecureRandom random = new SecureRandom();

    public String encrypt(String text, String base64Key) {
        byte[] iv = new byte[IV_LENGTH];
        random.nextBytes(iv); // a fresh IV every time: GCM must never reuse one with the same key

        try {
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.ENCRYPT_MODE, toKey(base64Key), new GCMParameterSpec(TAG_LENGTH_BITS, iv));
            byte[] encrypted = cipher.doFinal(text.getBytes(StandardCharsets.UTF_8)); // ciphertext + tag

            byte[] result = new byte[IV_LENGTH + encrypted.length];
            System.arraycopy(iv, 0, result, 0, IV_LENGTH);
            System.arraycopy(encrypted, 0, result, IV_LENGTH, encrypted.length);
            return Base64.getEncoder().encodeToString(result);
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("Could not encrypt the text.", e);
        }
    }

    /** Used only by the tests; the app does the same in Dart. */
    public String decrypt(String base64Value, String base64Key) {
        byte[] data = Base64.getDecoder().decode(base64Value);
        try {
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, toKey(base64Key), new GCMParameterSpec(TAG_LENGTH_BITS, data, 0, IV_LENGTH));
            byte[] text = cipher.doFinal(data, IV_LENGTH, data.length - IV_LENGTH);
            return new String(text, StandardCharsets.UTF_8);
        } catch (GeneralSecurityException e) {
            throw new IllegalArgumentException("Wrong key, or the data was changed.", e);
        }
    }

    /** A key is 32 random bytes written as Base64 (44 characters). */
    public static boolean isValidKey(String base64Key) {
        try {
            return base64Key != null && Base64.getDecoder().decode(base64Key.trim()).length == 32;
        } catch (IllegalArgumentException e) {
            return false; // not Base64 at all
        }
    }

    private static SecretKeySpec toKey(String base64Key) {
        byte[] key = Base64.getDecoder().decode(base64Key);
        if (key.length != 32) {
            throw new IllegalArgumentException("An AES-256 key must be 32 bytes.");
        }
        return new SecretKeySpec(key, "AES");
    }
}
