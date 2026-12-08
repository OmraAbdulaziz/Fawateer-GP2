package sa.edu.imsiu.fawateer.backend.dto;

import sa.edu.imsiu.fawateer.backend.entity.Category;

public record IngestResponse(Long receiptId, Category category) {
}
