package sa.edu.imsiu.fawateer.backend.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import jakarta.validation.Valid;
import sa.edu.imsiu.fawateer.backend.dto.CategoryRequest;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptDetailResponse;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptSummaryResponse;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.service.ReceiptService;
import sa.edu.imsiu.fawateer.backend.service.ScanService;

/** UC6 view and search receipts, UC3 change the category, UC5 add or edit a receipt. */
@RestController
@RequestMapping("/api/receipts")
public class ReceiptController {

    private final ReceiptService receiptService;
    private final ScanService scanService;

    public ReceiptController(ReceiptService receiptService, ScanService scanService) {
        this.receiptService = receiptService;
        this.scanService = scanService;
    }

    @GetMapping
    public List<ReceiptSummaryResponse> list(@AuthenticationPrincipal Jwt jwt,
                                     @RequestParam(required = false) String q,
                                     @RequestParam(required = false) Category category,
                                     @RequestParam(required = false) ReceiptSource source,
                                     @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
                                     @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to) {
        return receiptService.getReceipts(userId(jwt), q, category, source, from, to);
    }

    @GetMapping("/{id}")
    public ReceiptDetailResponse detail(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        return receiptService.getReceiptDetail(userId(jwt), id);
    }

    @PutMapping("/{id}/category")
    public ReceiptDetailResponse changeCategory(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                        @Valid @RequestBody CategoryRequest request) {
        return receiptService.changeCategory(userId(jwt), id, request.category());
    }

    /** Returns the filled form only; nothing is saved until the user checks it. */
    @PostMapping("/scan")
    public ReceiptForm scan(@AuthenticationPrincipal Jwt jwt, @RequestParam("image") MultipartFile image)
            throws IOException {
        return scanService.scanReceipt(userId(jwt), image);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ReceiptDetailResponse create(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody ReceiptForm form) {
        return receiptService.createReceipt(userId(jwt), form);
    }

    @PutMapping("/{id}")
    public ReceiptDetailResponse update(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                        @Valid @RequestBody ReceiptForm form) {
        return receiptService.updateReceipt(userId(jwt), id, form);
    }

    @GetMapping("/{id}/image")
    public ResponseEntity<byte[]> image(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) throws IOException {
        String imagePath = receiptService.getImagePath(userId(jwt), id);
        MediaType type = MediaTypeFactory.getMediaType(imagePath).orElse(MediaType.IMAGE_JPEG);
        return ResponseEntity.ok().contentType(type).body(scanService.loadPhoto(imagePath));
    }

    private static UUID userId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
