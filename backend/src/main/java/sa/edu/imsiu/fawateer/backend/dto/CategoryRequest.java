package sa.edu.imsiu.fawateer.backend.dto;

import jakarta.validation.constraints.NotNull;

import sa.edu.imsiu.fawateer.backend.entity.Category;

public record CategoryRequest(@NotNull Category category) {
}
