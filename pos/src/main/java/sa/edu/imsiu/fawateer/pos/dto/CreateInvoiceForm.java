package sa.edu.imsiu.fawateer.pos.dto;

import java.util.HashMap;
import java.util.Map;

/**
 * The "Create Invoice" form. The quantity boxes are named quantities[productId],
 * so Spring fills the map product id -> quantity; an empty box means the product is not bought.
 */
public class CreateInvoiceForm {

    private Integer shopId;
    private Integer customerId;
    private Map<Integer, Integer> quantities = new HashMap<>();

    public Integer getShopId() { return shopId; }
    public void setShopId(Integer shopId) { this.shopId = shopId; }

    public Integer getCustomerId() { return customerId; }
    public void setCustomerId(Integer customerId) { this.customerId = customerId; }

    public Map<Integer, Integer> getQuantities() { return quantities; }
    public void setQuantities(Map<Integer, Integer> quantities) { this.quantities = quantities; }
}
