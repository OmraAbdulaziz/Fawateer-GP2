package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptFormItem;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/** Access control, and saving the "add receipt" form (UC5). */
class ReceiptServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final long MOHAMMEDS_RECEIPT = 45L;
    private static final String PHOTO_ID = "0f8fad5b-d9cb-469f-a165-70867728950e.jpg";

    private final ReceiptRepository receiptRepository = mock(ReceiptRepository.class);
    private final WarrantyRepository warrantyRepository = mock(WarrantyRepository.class);
    private final AiService aiService = mock(AiService.class);
    private final ScanService scanService = mock(ScanService.class);
    private final ReceiptService receiptService = new ReceiptService(receiptRepository, warrantyRepository,
            aiService, scanService, Clock.fixed(Instant.parse("2026-10-11T09:00:00Z"), AppConfig.RIYADH));

    @Test
    void openingAnotherUsersReceiptGives404() {
        // Receipt 45 belongs to Mohammed, so the query for Omar finds nothing.
        when(receiptRepository.findByIdAndUserId(MOHAMMEDS_RECEIPT, OMAR)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> receiptService.getReceiptDetail(OMAR, MOHAMMEDS_RECEIPT))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("404");
    }

    @Test
    void formWithAPhotoIsSavedAsScannedWithVatAndAiCategory() {
        when(scanService.checkPhoto(OMAR, PHOTO_ID)).thenReturn(OMAR + "/" + PHOTO_ID);
        when(aiService.categorize(any())).thenReturn(Category.GROCERIES);
        when(aiService.findDeadlines(any())).thenReturn(List.of());
        // Only for the response after saving; not checked here.
        when(receiptRepository.findByIdAndUserId(any(), eq(OMAR))).thenReturn(Optional.of(new Receipt()));

        ReceiptForm form = new ReceiptForm("أسواق الواحة", LocalDate.of(2026, 10, 10), LocalTime.of(19, 30),
                new BigDecimal("115.00"),
                List.of(new ReceiptFormItem("حليب", 2, new BigDecimal("10.50"), null),
                        new ReceiptFormItem("Rice 5kg", 1, new BigDecimal("94.00"), null)),
                null, null, null, PHOTO_ID); // no category: the AI chooses

        receiptService.createReceipt(OMAR, form);

        ArgumentCaptor<Receipt> savedReceipt = ArgumentCaptor.forClass(Receipt.class);
        verify(receiptRepository).saveAndFlush(savedReceipt.capture());
        Receipt saved = savedReceipt.getValue();

        assertThat(saved.getSource()).isEqualTo(ReceiptSource.SCANNED);
        assertThat(saved.getImagePath()).isEqualTo(OMAR + "/" + PHOTO_ID);
        assertThat(saved.getCategory()).isEqualTo(Category.GROCERIES);
        // 115.00 includes 15% VAT: VAT = 115 x 15 / 115 = 15.00, before VAT = 100.00
        assertThat(saved.getVatAmount()).isEqualByComparingTo("15.00");
        assertThat(saved.getSubtotal()).isEqualByComparingTo("100.00");
        assertThat(saved.getItems().get(0).getNameAr()).isEqualTo("حليب");
        assertThat(saved.getItems().get(0).getLineTotal()).isEqualByComparingTo("21.00");
        assertThat(saved.getItems().get(1).getNameEn()).isEqualTo("Rice 5kg");
    }

    @Test
    void zeroTouchReceiptsCannotBeEdited() {
        Receipt fromShop = new Receipt();
        fromShop.setSource(ReceiptSource.ZERO_TOUCH);
        when(receiptRepository.findByIdAndUserId(1L, OMAR)).thenReturn(Optional.of(fromShop));

        ReceiptForm form = new ReceiptForm("Noor Electronics", LocalDate.of(2026, 10, 10), null,
                new BigDecimal("50.00"), List.of(new ReceiptFormItem("Cable", 1, new BigDecimal("50.00"), null)),
                null, null, null, null);

        assertThatThrownBy(() -> receiptService.updateReceipt(OMAR, 1L, form))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("403");
    }
}
