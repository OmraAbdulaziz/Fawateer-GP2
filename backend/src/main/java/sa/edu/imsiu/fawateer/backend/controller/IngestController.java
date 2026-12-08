package sa.edu.imsiu.fawateer.backend.controller;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import sa.edu.imsiu.fawateer.backend.dto.IngestResponse;
import sa.edu.imsiu.fawateer.backend.service.IngestService;
import sa.edu.imsiu.fawateer.backend.service.NotificationService;

/** UC2: Zero-Touch receipts from the Hub, signed with a shared secret (X-Hub-Signature) instead of a JWT. */
@RestController
@RequestMapping("/api/ingest")
public class IngestController {

    private final IngestService ingestService;
    private final NotificationService notificationService;

    public IngestController(IngestService ingestService, NotificationService notificationService) {
        this.ingestService = ingestService;
        this.notificationService = notificationService;
    }

    /** Raw bytes, because the signature covers exactly these bytes. The push is sent after the receipt is committed. */
    @PostMapping("/receipts")
    @ResponseStatus(HttpStatus.CREATED)
    public IngestResponse receiveReceipt(@RequestHeader(value = "X-Hub-Signature", required = false) String signature,
                                         @RequestBody(required = false) byte[] body) {
        IngestResponse response = ingestService.receiveReceipt(body, signature);
        notificationService.notifyNewReceipt(response.receiptId());
        return response;
    }
}
