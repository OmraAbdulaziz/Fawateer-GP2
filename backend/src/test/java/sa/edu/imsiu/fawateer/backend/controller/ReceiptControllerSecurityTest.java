package sa.edu.imsiu.fawateer.backend.controller;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import sa.edu.imsiu.fawateer.backend.config.SecurityConfig;
import sa.edu.imsiu.fawateer.backend.service.ReceiptService;
import sa.edu.imsiu.fawateer.backend.service.ScanService;

/** Security tests: JWT is required, and bad input gets a clear 400 error. */
@WebMvcTest(ReceiptController.class)
@Import(SecurityConfig.class)
@TestPropertySource(properties = "fawateer.jwt-secret=test-secret-that-is-at-least-32-characters-long")
class ReceiptControllerSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ReceiptService receiptService;

    @MockitoBean
    private ScanService scanService;

    @Test
    void requestWithoutTokenIsRefused() throws Exception {
        mockMvc.perform(get("/api/receipts"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Please log in again."));
    }

    @Test
    void requestWithForgedTokenIsRefused() throws Exception {
        mockMvc.perform(get("/api/receipts").header("Authorization", "Bearer not.a.real-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void unknownCategoryIsRejectedWith400() throws Exception {
        mockMvc.perform(put("/api/receipts/14/category")
                        .with(jwt().jwt(token -> token.subject("11111111-1111-1111-1111-111111111111")))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"category\": \"FOO\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));
    }
}
