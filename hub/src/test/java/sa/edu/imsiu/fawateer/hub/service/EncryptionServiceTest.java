package sa.edu.imsiu.fawateer.hub.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;

import org.junit.jupiter.api.Test;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

/** AES-256-GCM with Arabic text, plus the shared test vector that the app's Dart test also decrypts. */
class EncryptionServiceTest {

    private static final String ARABIC_TEXT = "ميتفورمين 500 ملغ 30 قرص";
    private static final Path TEST_VECTOR = Path.of("src", "test", "resources", "crypto-test-vector.json");

    private final EncryptionService encryptionService = new EncryptionService();
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Test
    void encryptThenDecryptGivesBackTheSameArabicText() throws Exception {
        String key = testKey();

        String encrypted = encryptionService.encrypt(ARABIC_TEXT, key);
        assertThat(encryptionService.decrypt(encrypted, key)).isEqualTo(ARABIC_TEXT);

        // A new random IV every time: the same text never looks the same twice.
        assertThat(encryptionService.encrypt(ARABIC_TEXT, key)).isNotEqualTo(encrypted);

        // Another key cannot read it.
        String otherKey = Base64.getEncoder().encodeToString(new byte[32]);
        assertThatThrownBy(() -> encryptionService.decrypt(encrypted, otherKey))
                .isInstanceOf(IllegalArgumentException.class);

        // The shared test vector: written once, then always checked. The Dart test reads the same file.
        if (!Files.exists(TEST_VECTOR)) {
            Map<String, String> vector = new LinkedHashMap<>();
            vector.put("algorithm", "AES-256-GCM, Base64(12-byte IV + ciphertext + 16-byte tag), UTF-8 text");
            vector.put("key", key);
            vector.put("plaintext", ARABIC_TEXT);
            vector.put("encrypted", encrypted);
            Files.writeString(TEST_VECTOR,
                    objectMapper.writerWithDefaultPrettyPrinter().writeValueAsString(vector), StandardCharsets.UTF_8);
        }
        JsonNode vector = objectMapper.readTree(Files.readString(TEST_VECTOR, StandardCharsets.UTF_8));
        assertThat(encryptionService.decrypt(vector.path("encrypted").asText(), vector.path("key").asText()))
                .isEqualTo(vector.path("plaintext").asText());
    }

    /** A fixed test key (bytes 0, 1, 2 ... 31). It is not a real customer's key. */
    private static String testKey() {
        byte[] key = new byte[32];
        for (int i = 0; i < key.length; i++) {
            key[i] = (byte) i;
        }
        return Base64.getEncoder().encodeToString(key);
    }
}
