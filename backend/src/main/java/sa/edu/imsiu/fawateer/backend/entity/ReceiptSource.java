package sa.edu.imsiu.fawateer.backend.entity;

public enum ReceiptSource {
    ZERO_TOUCH, // sent by the Hub after a card payment
    SCANNED,    // from a photo of a paper receipt
    MANUAL      // typed by hand
}
