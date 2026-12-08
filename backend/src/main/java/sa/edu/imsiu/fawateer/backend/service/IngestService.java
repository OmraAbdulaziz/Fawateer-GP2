package sa.edu.imsiu.fawateer.backend.service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;
import java.util.Set;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import jakarta.validation.Validator;
import sa.edu.imsiu.fawateer.backend.dto.IngestReceiptItem;
import sa.edu.imsiu.fawateer.backend.dto.IngestReceiptRequest;
import sa.edu.imsiu.fawateer.backend.dto.IngestResponse;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;

/** UC2: receives a Zero-Touch receipt from the Hub, checks it, and saves it through the AI (UC3, UC4). */
@Service
public class IngestService {

    private static final Logger log = LoggerFactory.getLogger(IngestService.class);

    private final ReceiptService receiptService;
    private final ReceiptRepository receiptRepository;
    private final UserRepository userRepository;
    private final ObjectMapper objectMapper;
    private final Validator validator;
    private final byte[] hubSecret; // HUB_INGEST_SECRET, shared with the Hub only

    public IngestService(ReceiptService receiptService, ReceiptRepository receiptRepository,
                         UserRepository userRepository, ObjectMapper objectMapper, Validator validator,
                         @Value("${fawateer.hub-ingest-secret}") String hubSecret) {
        this.receiptService = receiptService;
        this.receiptRepository = receiptRepository;
        this.userRepository = userRepository;
        this.objectMapper = objectMapper;
        this.validator = validator;
        this.hubSecret = hubSecret.getBytes(StandardCharsets.UTF_8);
    }

    @Transactional
    public IngestResponse receiveReceipt(byte[] body, String signature) {
        long start = System.currentTimeMillis();
        if (body == null) {
            body = new byte[0];
        }

        checkSignature(body, signature); // before anything in the body is read
        IngestReceiptRequest request = readReceipt(body);

        if (!userRepository.existsById(request.fawateerUserId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unknown user.");
        }
        if (receiptRepository.existsByHubReference(request.hubReference())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This receipt was already received.");
        }

        Receipt receipt = toReceipt(request);
        receiptService.saveWithAi(receipt, null); // null: the AI chooses the category

        log.info("Receipt {} from the Hub saved as #{} ({}) in {} ms",
                request.invoiceNumber(), receipt.getId(), receipt.getCategory(), System.currentTimeMillis() - start);
        return new IngestResponse(receipt.getId(), receipt.getCategory());
    }

    /** The signature is HMAC-SHA256 of the exact body bytes with the shared secret, as lowercase hex. */
    private void checkSignature(byte[] body, String signature) {
        byte[] expected = hmacSha256Hex(body).getBytes(StandardCharsets.UTF_8);
        byte[] received = signature == null ? new byte[0]
                : signature.trim().toLowerCase(Locale.ROOT).getBytes(StandardCharsets.UTF_8);

        // Constant-time compare, so the signature cannot be guessed from response times.
        if (!MessageDigest.isEqual(expected, received)) {
            log.warn("A receipt was refused: missing or wrong Hub signature.");
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid Hub signature.");
        }
    }

    private String hmacSha256Hex(byte[] body) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(hubSecret, "HmacSHA256"));
            return HexFormat.of().formatHex(mac.doFinal(body));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("HmacSHA256 is not available.", e);
        }
    }

    /** Bad fields give 400 with the list of fields (see GlobalExceptionHandler). */
    private IngestReceiptRequest readReceipt(byte[] body) {
        IngestReceiptRequest request;
        try {
            request = objectMapper.readValue(body, IngestReceiptRequest.class);
        } catch (IOException e) {
            log.warn("A receipt from the Hub could not be read: {}", e.getMessage());
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "The receipt is not valid JSON.");
        }
        if (request == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "The receipt is empty.");
        }

        Set<ConstraintViolation<IngestReceiptRequest>> problems = validator.validate(request);
        if (!problems.isEmpty()) {
            throw new ConstraintViolationException(problems);
        }

        // Rules that need two fields together.
        List<IngestReceiptItem> items = request.items();
        for (int i = 0; i < items.size(); i++) {
            IngestReceiptItem item = items.get(i);
            if (item.sensitive()) {
                if (item.encryptedNameAr() == null || item.encryptedNameAr().isBlank()
                        || item.generalCategory() == null || item.generalCategory() == Category.UNCATEGORIZED) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                            "Item " + (i + 1) + ": a sensitive item needs encryptedNameAr and a generalCategory.");
                }
            } else if (isBlank(item.nameAr()) && isBlank(item.nameEn())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "Item " + (i + 1) + ": a normal item needs nameAr or nameEn.");
            }
        }
        return request;
    }

    private static Receipt toReceipt(IngestReceiptRequest request) {
        Receipt receipt = new Receipt();
        receipt.setUserId(request.fawateerUserId());
        receipt.setSource(ReceiptSource.ZERO_TOUCH);
        receipt.setHubReference(request.hubReference());
        receipt.setInvoiceNumber(request.invoiceNumber());
        receipt.setMerchantName(request.merchantName());
        receipt.setMerchantVatNumber(request.merchantVatNumber());
        receipt.setBranch(request.branch());
        receipt.setIssuedAt(request.issuedAt());
        receipt.setSubtotal(request.subtotal());
        receipt.setVatAmount(request.vatAmount());
        receipt.setTotal(request.total());
        receipt.setCurrency(request.currency());
        receipt.setPaymentMethod(request.paymentMethod());
        receipt.setReturnPolicyText(request.returnPolicyText());

        for (IngestReceiptItem hubItem : request.items()) {
            ReceiptItem item = new ReceiptItem();
            item.setSensitive(hubItem.sensitive());
            if (hubItem.sensitive()) {
                // Privacy: keep only the encrypted names, even if a readable name was sent by mistake.
                item.setEncryptedNameAr(hubItem.encryptedNameAr());
                item.setEncryptedNameEn(hubItem.encryptedNameEn());
                item.setGeneralCategory(hubItem.generalCategory());
            } else {
                item.setNameAr(hubItem.nameAr());
                item.setNameEn(hubItem.nameEn());
                item.setWarrantyText(hubItem.warrantyText());
            }
            item.setQuantity(hubItem.quantity());
            item.setUnitPrice(hubItem.unitPrice());
            item.setVatRate(hubItem.vatRate());
            item.setLineTotal(hubItem.lineTotal());
            item.setReceipt(receipt);
            receipt.getItems().add(item);
        }
        return receipt;
    }

    private static boolean isBlank(String text) {
        return text == null || text.isBlank();
    }
}
