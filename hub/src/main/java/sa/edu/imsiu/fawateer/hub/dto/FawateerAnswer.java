package sa.edu.imsiu.fawateer.hub.dto;

/** Fawateer's answer to a receipt: the HTTP status and the JSON body as text. */
public record FawateerAnswer(int status, String body) {
}
