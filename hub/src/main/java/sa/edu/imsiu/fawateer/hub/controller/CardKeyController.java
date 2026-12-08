package sa.edu.imsiu.fawateer.hub.controller;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import sa.edu.imsiu.fawateer.hub.dto.PhoneKeyRequest;
import sa.edu.imsiu.fawateer.hub.service.CardKeyService;

/**
 * The customer's phone gives the Hub its key for sensitive items (simulates card linking, UC1).
 * The key goes only one way: no endpoint returns it.
 */
@RestController
@RequestMapping("/api/cards")
public class CardKeyController {

    private final CardKeyService cardKeyService;

    public CardKeyController(CardKeyService cardKeyService) {
        this.cardKeyService = cardKeyService;
    }

    @PutMapping("/key")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void saveKey(@RequestBody PhoneKeyRequest request) {
        cardKeyService.saveKeyFromPhone(request.fawateerUserId(), request.key());
    }
}
