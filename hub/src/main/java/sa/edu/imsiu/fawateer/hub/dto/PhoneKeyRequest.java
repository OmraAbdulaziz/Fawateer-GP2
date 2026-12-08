package sa.edu.imsiu.fawateer.hub.dto;

import java.util.UUID;

/** Body of PUT /api/cards/key: which customer, and the key their phone made (Base64, 32 bytes). */
public record PhoneKeyRequest(UUID fawateerUserId, String key) {
}
