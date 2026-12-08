package sa.edu.imsiu.fawateer.backend.dto;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;

public record DeadlineResponse(
        Long receiptId,
        String merchantName,
        Warranty.Type type,
        String itemNameAr,   // null for a return period, because it covers the whole receipt
        String itemNameEn,
        int periodValue,
        Warranty.PeriodUnit periodUnit,
        LocalDate endDate,
        long daysLeft) {

    public static DeadlineResponse from(Warranty warranty, LocalDate today) {
        ReceiptItem item = warranty.getReceiptItem();
        String itemNameAr = null;
        String itemNameEn = null;
        if (item != null) {
            itemNameAr = item.getNameAr();
            itemNameEn = item.getNameEn();
        }
        long daysLeft = ChronoUnit.DAYS.between(today, warranty.getEndDate());

        return new DeadlineResponse(
                warranty.getReceipt().getId(),
                warranty.getReceipt().getMerchantName(),
                warranty.getType(),
                itemNameAr,
                itemNameEn,
                warranty.getPeriodValue(),
                warranty.getPeriodUnit(),
                warranty.getEndDate(),
                daysLeft);
    }
}
