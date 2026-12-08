package sa.edu.imsiu.fawateer.hub.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.OffsetDateTime;
import java.util.Base64;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.hub.entity.RegisteredCard;
import sa.edu.imsiu.fawateer.hub.repository.RegisteredCardRepository;

/** The customer's phone gives the Hub its key. The database is faked. */
class CardKeyServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");

    private final RegisteredCardRepository repository = mock(RegisteredCardRepository.class);
    private final CardKeyService service = new CardKeyService(repository);

    @Test
    void theKeyFromThePhoneReplacesTheCardKey() {
        RegisteredCard card = new RegisteredCard(1, "V0010ADAC97EOZDKO99OE8U1H8IFV", OMAR, "old-key",
                OffsetDateTime.now(), true);
        when(repository.findByFawateerUserId(OMAR)).thenReturn(List.of(card));
        String phoneKey = Base64.getEncoder().encodeToString(new byte[32]); // 32 bytes, like the phone makes

        service.saveKeyFromPhone(OMAR, phoneKey);

        assertThat(card.getCustomerEncryptionKey()).isEqualTo(phoneKey);
    }

    @Test
    void aBadKeyOrACustomerWithoutACardIsRefused() {
        when(repository.findByFawateerUserId(OMAR)).thenReturn(List.of());
        String goodKey = Base64.getEncoder().encodeToString(new byte[32]);

        assertThatThrownBy(() -> service.saveKeyFromPhone(OMAR, "not-a-key"))
                .isInstanceOf(ResponseStatusException.class).hasMessageContaining("400");
        assertThatThrownBy(() -> service.saveKeyFromPhone(OMAR, goodKey))
                .isInstanceOf(ResponseStatusException.class).hasMessageContaining("404");
    }
}
