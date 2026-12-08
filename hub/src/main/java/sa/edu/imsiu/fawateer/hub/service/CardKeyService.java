package sa.edu.imsiu.fawateer.hub.service;

import java.util.List;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.hub.entity.RegisteredCard;
import sa.edu.imsiu.fawateer.hub.repository.RegisteredCardRepository;

/**
 * Saves the AES-256 key that the customer's phone generated for sensitive items.
 * Only the Hub and the phone have it; Fawateer's server never does.
 */
@Service
public class CardKeyService {

    private static final Logger log = LoggerFactory.getLogger(CardKeyService.class);

    private final RegisteredCardRepository registeredCardRepository;

    public CardKeyService(RegisteredCardRepository registeredCardRepository) {
        this.registeredCardRepository = registeredCardRepository;
    }

    @Transactional
    public void saveKeyFromPhone(UUID fawateerUserId, String key) {
        if (fawateerUserId == null || !EncryptionService.isValidKey(key)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "A key must be 32 bytes, written in Base64.");
        }
        List<RegisteredCard> cards = registeredCardRepository.findByFawateerUserId(fawateerUserId);
        if (cards.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "This customer has no linked card.");
        }
        for (RegisteredCard card : cards) {
            card.setCustomerEncryptionKey(key.trim()); // JPA saves the change when the transaction ends
        }
        // Log only a short prefix, never the key itself.
        log.info("Customer {}: the phone set its key ({}...)", fawateerUserId, key.trim().substring(0, 6));
    }
}
