package sa.edu.imsiu.fawateer.backend.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptDetailResponse;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptFormItem;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptSummaryResponse;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/** UC5, UC6: receipt search and detail, category changes, and the "add receipt" form. */
@Service
public class ReceiptService {

    private static final LocalDate EARLIEST_DATE = LocalDate.of(2000, 1, 1);
    private static final LocalDate LATEST_DATE = LocalDate.of(2100, 1, 1);

    private static final BigDecimal VAT_RATE = new BigDecimal("15.00"); // percent
    private static final Pattern ARABIC_LETTER = Pattern.compile("\\p{InArabic}");
    private static final Pattern VAT_NUMBER = Pattern.compile("\\d{15}");

    private final ReceiptRepository receiptRepository;
    private final WarrantyRepository warrantyRepository;
    private final AiService aiService;
    private final ScanService scanService;
    private final Clock clock;

    public ReceiptService(ReceiptRepository receiptRepository, WarrantyRepository warrantyRepository,
                          AiService aiService, ScanService scanService, Clock clock) {
        this.receiptRepository = receiptRepository;
        this.warrantyRepository = warrantyRepository;
        this.aiService = aiService;
        this.scanService = scanService;
        this.clock = clock;
    }

    /** Every filter is optional (null = not used). "to" includes the whole last day. */
    @Transactional(readOnly = true)
    public List<ReceiptSummaryResponse> getReceipts(UUID userId, String search, Category category,
                                                    ReceiptSource source, LocalDate from, LocalDate to) {
        if (from == null) {
            from = EARLIEST_DATE;
        }
        if (to == null) {
            to = LATEST_DATE;
        }
        OffsetDateTime fromTime = AppConfig.startOfDay(from);
        OffsetDateTime toTime = AppConfig.startOfDay(to.plusDays(1));

        // "%" alone matches every receipt.
        String searchPattern = "%";
        if (search != null && !search.isBlank()) {
            searchPattern = "%" + search.trim().toLowerCase(Locale.ROOT) + "%";
        }

        List<Receipt> receipts = receiptRepository.search(userId, category, source, fromTime, toTime, searchPattern);

        List<ReceiptSummaryResponse> result = new ArrayList<>();
        for (Receipt receipt : receipts) {
            result.add(ReceiptSummaryResponse.from(receipt));
        }
        return result;
    }

    @Transactional(readOnly = true)
    public ReceiptDetailResponse getReceiptDetail(UUID userId, Long receiptId) {
        Receipt receipt = findOwnReceipt(userId, receiptId);
        return ReceiptDetailResponse.from(receipt,
                warrantyRepository.findByReceiptIdOrderByEndDateAsc(receiptId),
                LocalDate.now(clock));
    }

    /** UC3: the user corrects the AI's category. */
    @Transactional
    public ReceiptDetailResponse changeCategory(UUID userId, Long receiptId, Category category) {
        Receipt receipt = findOwnReceipt(userId, receiptId);
        receipt.setCategory(category);
        return getReceiptDetail(userId, receiptId);
    }

    @Transactional
    public ReceiptDetailResponse createReceipt(UUID userId, ReceiptForm form) {
        Receipt receipt = new Receipt();
        receipt.setUserId(userId);
        if (form.imageId() != null) {
            receipt.setSource(ReceiptSource.SCANNED);
            receipt.setImagePath(scanService.checkPhoto(userId, form.imageId()));
        } else {
            receipt.setSource(ReceiptSource.MANUAL);
        }
        copyForm(form, receipt);
        saveWithAi(receipt, form.category());
        return getReceiptDetail(userId, receipt.getId());
    }

    @Transactional
    public ReceiptDetailResponse updateReceipt(UUID userId, Long receiptId, ReceiptForm form) {
        Receipt receipt = findOwnReceipt(userId, receiptId);
        if (receipt.getSource() == ReceiptSource.ZERO_TOUCH) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Receipts from shops cannot be edited.");
        }

        // The old deadlines point to the old items, so they are deleted first.
        warrantyRepository.deleteAll(warrantyRepository.findByReceiptIdOrderByEndDateAsc(receiptId));
        warrantyRepository.flush();
        receipt.getItems().clear(); // orphanRemoval deletes the old items

        copyForm(form, receipt);
        saveWithAi(receipt, form.category());
        return getReceiptDetail(userId, receipt.getId());
    }

    /** UC3 and UC4 for every new or edited receipt, including Zero-Touch ones from the Hub. */
    @Transactional
    public Receipt saveWithAi(Receipt receipt, Category chosenCategory) {
        if (chosenCategory != null) {
            receipt.setCategory(chosenCategory);
        } else {
            receipt.setCategory(aiService.categorize(receipt));
        }
        receiptRepository.saveAndFlush(receipt); // items need ids before the deadlines can point to them
        warrantyRepository.saveAll(aiService.findDeadlines(receipt));
        return receipt;
    }

    @Transactional(readOnly = true)
    public String getImagePath(UUID userId, Long receiptId) {
        Receipt receipt = findOwnReceipt(userId, receiptId);
        if (receipt.getImagePath() == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "This receipt has no photo.");
        }
        return receipt.getImagePath();
    }

    /** Saudi prices include 15% VAT, so VAT = total x 15 / 115. */
    private void copyForm(ReceiptForm form, Receipt receipt) {
        if (form.date().isAfter(LocalDate.now(clock))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "The date cannot be in the future.");
        }
        LocalTime time = form.time() != null ? form.time() : LocalTime.NOON;
        receipt.setIssuedAt(form.date().atTime(time).atZone(AppConfig.RIYADH).toOffsetDateTime());

        receipt.setMerchantName(form.merchantName().trim());
        receipt.setMerchantVatNumber(getValidVatNumber(form.merchantVatNumber()));
        receipt.setReturnPolicyText(shorten(form.returnPolicyText()));

        BigDecimal vat = form.total().multiply(VAT_RATE).divide(new BigDecimal("115"), 2, RoundingMode.HALF_UP);
        receipt.setTotal(form.total());
        receipt.setVatAmount(vat);
        receipt.setSubtotal(form.total().subtract(vat));

        for (ReceiptFormItem formItem : form.items()) {
            ReceiptItem item = new ReceiptItem();
            String name = formItem.name().trim();
            if (ARABIC_LETTER.matcher(name).find()) {
                item.setNameAr(name);
            } else {
                item.setNameEn(name);
            }
            item.setQuantity(formItem.quantity());
            item.setUnitPrice(formItem.unitPrice());
            item.setVatRate(VAT_RATE);
            item.setLineTotal(formItem.unitPrice().multiply(BigDecimal.valueOf(formItem.quantity())));
            item.setWarrantyText(shorten(formItem.warrantyText()));
            item.setReceipt(receipt);
            receipt.getItems().add(item);
        }
    }

    /** 404 for another user's receipt, so we do not even confirm that it exists. */
    private Receipt findOwnReceipt(UUID userId, Long receiptId) {
        return receiptRepository.findByIdAndUserId(receiptId, userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Receipt not found."));
    }

    /** Kept only in the ZATCA format (15 digits), because the AI may misread it. */
    private static String getValidVatNumber(String vatNumber) {
        if (vatNumber == null) {
            return null;
        }
        String digits = vatNumber.replace(" ", "");
        return VAT_NUMBER.matcher(digits).matches() ? digits : null;
    }

    /** Text read from a photo can be long; the column holds 255 characters. */
    private static String shorten(String text) {
        if (text == null || text.isBlank()) {
            return null;
        }
        String trimmed = text.trim();
        return trimmed.length() <= 255 ? trimmed : trimmed.substring(0, 255);
    }
}
