package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;

import sa.edu.imsiu.fawateer.backend.entity.Category;

public record CategoryAmount(Category category, BigDecimal amount, BigDecimal percent) {
}
