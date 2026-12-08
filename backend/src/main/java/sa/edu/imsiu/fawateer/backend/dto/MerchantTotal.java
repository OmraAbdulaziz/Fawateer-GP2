package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;

public record MerchantTotal(String merchantName, BigDecimal total, int receiptCount) {
}
