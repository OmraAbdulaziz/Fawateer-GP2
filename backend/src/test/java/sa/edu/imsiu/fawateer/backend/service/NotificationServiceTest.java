package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import sa.edu.imsiu.fawateer.backend.entity.Notification;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.repository.NotificationRepository;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;

/** UC8: the "new receipt" notification, with mocked repositories. */
class NotificationServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final long RECEIPT_ID = 55L;

    private final NotificationRepository notificationRepository = mock(NotificationRepository.class);
    private final ReceiptRepository receiptRepository = mock(ReceiptRepository.class);
    private final UserRepository userRepository = mock(UserRepository.class);

    @Test
    void switchOffGivesNoListRowAndNoPush() {
        PushService pushService = mock(PushService.class);
        NotificationService service = new NotificationService(notificationRepository, receiptRepository, userRepository, pushService);
        User omar = givenOmarAndAReceipt();
        omar.setFcmToken("phone-token");
        omar.setNotifyNewReceipts(false);

        service.notifyNewReceipt(RECEIPT_ID);

        verify(notificationRepository, never()).save(any());
        verify(pushService, never()).send(any(), any(), any(), any());
    }

    @Test
    void userWithoutAPhoneTokenStillGetsTheListRowWithoutACrash() {
        // The real PushService without a Firebase file, so push is off.
        PushService pushService = new PushService("");
        NotificationService service = new NotificationService(notificationRepository, receiptRepository, userRepository, pushService);
        givenOmarAndAReceipt();

        service.notifyNewReceipt(RECEIPT_ID);

        ArgumentCaptor<Notification> saved = ArgumentCaptor.forClass(Notification.class);
        verify(notificationRepository).save(saved.capture());
        assertThat(saved.getValue().getType()).isEqualTo(Notification.Type.NEW_RECEIPT);
        assertThat(saved.getValue().getTitle()).isEqualTo("فاتورة جديدة");
        // Only the shop and the amount, never the item names.
        assertThat(saved.getValue().getBody()).isEqualTo("وصلت فاتورة من Al Shifa Pharmacy بمبلغ 1,259.90 ر.س");
    }

    private User givenOmarAndAReceipt() {
        User omar = new User();
        omar.setPreferredLanguage("ar");
        Receipt receipt = new Receipt();
        receipt.setUserId(OMAR);
        receipt.setInvoiceNumber("SHIFA-00002");
        receipt.setMerchantName("Al Shifa Pharmacy");
        receipt.setTotal(new BigDecimal("1259.90"));
        when(receiptRepository.findById(RECEIPT_ID)).thenReturn(Optional.of(receipt));
        when(userRepository.findById(OMAR)).thenReturn(Optional.of(omar));
        return omar;
    }
}
