package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.io.IOException;
import java.nio.file.Path;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.ai.chat.messages.Message;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.server.ResponseStatusException;

import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;

/** UC5 with a photo: the AI is mocked, and photos are saved in a temporary folder. */
class ScanServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");

    // JPEG files start with FF D8; the rest is filler.
    private static final byte[] JPEG_PHOTO = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};

    @TempDir
    Path uploadsDir;

    private final ChatModel chatModel = mock(ChatModel.class);
    private ScanService scanService;

    @BeforeEach
    void createService() {
        scanService = new ScanService(new AiService(chatModel, new ObjectMapper()), uploadsDir.toString());
    }

    @Test
    void readablePhotoFillsTheForm() throws IOException {
        when(chatModel.call(any(Message.class))).thenReturn("""
                {"isReceipt": true, "merchantName": "مقهى الزاوية", "merchantVatNumber": null,
                 "date": "2026-10-09", "time": "08:45",
                 "items": [{"name": "قهوة لاتيه", "quantity": 2, "unitPrice": 18, "warrantyText": null},
                           {"name": "كرواسون زعتر", "quantity": 1, "unitPrice": "12.00", "warrantyText": null}],
                 "total": 48.00, "returnPolicyText": null}
                """);

        ReceiptForm form = scanService.scanReceipt(OMAR, new MockMultipartFile("image", "receipt.jpg", "image/jpeg", JPEG_PHOTO));

        assertThat(form.merchantName()).isEqualTo("مقهى الزاوية");
        assertThat(form.date()).isEqualTo(LocalDate.of(2026, 10, 9));
        assertThat(form.time()).isEqualTo(LocalTime.of(8, 45));
        assertThat(form.items()).hasSize(2);
        assertThat(form.items().get(0).unitPrice()).isEqualByComparingTo("18.00");
        assertThat(form.items().get(1).unitPrice()).isEqualByComparingTo("12.00"); // given as text, still read
        assertThat(form.total()).isEqualByComparingTo("48.00");
        // Kept in Omar's own folder, under the id the app sends back when saving the form.
        assertThat(uploadsDir.resolve(OMAR.toString()).resolve(form.imageId())).exists();
    }

    @Test
    void photoThatIsNotAReceiptGives422AndIsNotKept() {
        when(chatModel.call(any(Message.class))).thenReturn("{\"isReceipt\": false}");
        MockMultipartFile photo = new MockMultipartFile("image", "cat.jpg", "image/jpeg", JPEG_PHOTO);

        assertThatThrownBy(() -> scanService.scanReceipt(OMAR, photo))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("422");
        assertThat(uploadsDir.resolve(OMAR.toString())).doesNotExist();
    }
}
