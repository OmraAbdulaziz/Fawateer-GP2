package sa.edu.imsiu.fawateer.backend.service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.util.MimeType;
import org.springframework.util.MimeTypeUtils;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;

/**
 * UC5: reads a receipt photo with the AI and keeps the photo so the user can view it later.
 * Photos are files in uploads/<user id>/; the database keeps only the path.
 */
@Service
public class ScanService {

    // Only names we generate are accepted, so a request can never point outside the user's own folder.
    private static final Pattern IMAGE_ID = Pattern.compile("[0-9a-f-]{36}\\.(jpg|png|webp)");

    private final AiService aiService;
    private final Path uploadsDir;

    public ScanService(AiService aiService, @Value("${fawateer.uploads-dir}") String uploadsDir) {
        this.aiService = aiService;
        this.uploadsDir = Path.of(uploadsDir).toAbsolutePath().normalize();
    }

    public ReceiptForm scanReceipt(UUID userId, MultipartFile image) throws IOException {
        byte[] photo = image.getBytes();
        String extension = getImageType(photo);
        if (extension == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Please choose a photo (JPG, PNG or WebP).");
        }

        // Throws if the AI cannot read it, so unreadable photos are never stored.
        ReceiptForm form = aiService.readReceiptPhoto(photo, getMimeType(extension));

        String imageId = UUID.randomUUID() + "." + extension;
        Path userFolder = uploadsDir.resolve(userId.toString());
        Files.createDirectories(userFolder);
        Files.write(userFolder.resolve(imageId), photo);
        return form.withImageId(imageId);
    }

    /** Returns the path to store, only if the photo is in this user's own folder. */
    public String checkPhoto(UUID userId, String imageId) {
        if (!IMAGE_ID.matcher(imageId).matches()
                || !Files.exists(uploadsDir.resolve(userId.toString()).resolve(imageId))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "The photo was not found. Please scan the receipt again.");
        }
        return userId + "/" + imageId;
    }

    /** The caller must already have checked that the receipt belongs to the user. */
    public byte[] loadPhoto(String imagePath) throws IOException {
        Path file = uploadsDir.resolve(imagePath);
        if (!Files.exists(file)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Photo not found.");
        }
        return Files.readAllBytes(file);
    }

    /** Checks the first bytes, because a file name can lie. Null if not JPG, PNG or WebP. */
    private static String getImageType(byte[] bytes) {
        if (bytes.length > 12) {
            if ((bytes[0] & 0xFF) == 0xFF && (bytes[1] & 0xFF) == 0xD8) {
                return "jpg";
            }
            if ((bytes[0] & 0xFF) == 0x89 && bytes[1] == 'P' && bytes[2] == 'N' && bytes[3] == 'G') {
                return "png";
            }
            if (bytes[0] == 'R' && bytes[1] == 'I' && bytes[2] == 'F' && bytes[3] == 'F'
                    && bytes[8] == 'W' && bytes[9] == 'E' && bytes[10] == 'B' && bytes[11] == 'P') {
                return "webp";
            }
        }
        return null;
    }

    private static MimeType getMimeType(String extension) {
        return switch (extension) {
            case "png" -> MimeTypeUtils.IMAGE_PNG;
            case "webp" -> MimeType.valueOf("image/webp");
            default -> MimeTypeUtils.IMAGE_JPEG;
        };
    }
}
