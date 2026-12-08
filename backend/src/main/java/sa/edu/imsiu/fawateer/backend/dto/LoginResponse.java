package sa.edu.imsiu.fawateer.backend.dto;

public record LoginResponse(String token, UserResponse user) {
}
