package sa.edu.imsiu.fawateer.pos.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import sa.edu.imsiu.fawateer.pos.dto.CreateInvoiceForm;
import sa.edu.imsiu.fawateer.pos.entity.DemoCustomer;
import sa.edu.imsiu.fawateer.pos.entity.Invoice;
import sa.edu.imsiu.fawateer.pos.entity.InvoiceItem;
import sa.edu.imsiu.fawateer.pos.entity.Product;
import sa.edu.imsiu.fawateer.pos.entity.Shop;
import sa.edu.imsiu.fawateer.pos.repository.DemoCustomerRepository;
import sa.edu.imsiu.fawateer.pos.repository.InvoiceRepository;
import sa.edu.imsiu.fawateer.pos.repository.ProductRepository;
import sa.edu.imsiu.fawateer.pos.repository.ShopRepository;

/** The cash register: creates invoices (totals, 15% VAT, invoice number) and lists the data the page needs. */
@Service
public class InvoiceService {

    private static final Logger log = LoggerFactory.getLogger(InvoiceService.class);

    private static final BigDecimal VAT_RATE = new BigDecimal("15.00"); // percent, Saudi Arabia
    private static final int MAX_QUANTITY = 99;

    private final ShopRepository shopRepository;
    private final ProductRepository productRepository;
    private final DemoCustomerRepository demoCustomerRepository;
    private final InvoiceRepository invoiceRepository;

    public InvoiceService(ShopRepository shopRepository, ProductRepository productRepository,
                          DemoCustomerRepository demoCustomerRepository, InvoiceRepository invoiceRepository) {
        this.shopRepository = shopRepository;
        this.productRepository = productRepository;
        this.demoCustomerRepository = demoCustomerRepository;
        this.invoiceRepository = invoiceRepository;
    }

    public List<Shop> getShops() {
        return shopRepository.findAll(Sort.by("id"));
    }

    public List<Product> getProducts(Integer shopId) {
        return productRepository.findByShopIdOrderById(shopId);
    }

    public List<DemoCustomer> getCustomers() {
        return demoCustomerRepository.findAll(Sort.by("id"));
    }

    public List<Invoice> getRecentInvoices() {
        return invoiceRepository.findTop10ByOrderByIdDesc();
    }

    /** Saves a NEW invoice for the Hub to pick up; a bad form gives an IllegalArgumentException with a plain message. */
    @Transactional
    public Invoice createInvoice(CreateInvoiceForm form) {
        if (form.getShopId() == null) {
            throw new IllegalArgumentException("Choose a shop.");
        }
        Shop shop = shopRepository.findById(form.getShopId())
                .orElseThrow(() -> new IllegalArgumentException("Choose a shop."));
        if (form.getCustomerId() == null) {
            throw new IllegalArgumentException("Choose a customer.");
        }
        DemoCustomer customer = demoCustomerRepository.findById(form.getCustomerId())
                .orElseThrow(() -> new IllegalArgumentException("Choose a customer."));

        Invoice invoice = new Invoice();

        invoice.setShopId(shop.getId());
        invoice.setMerchantName(shop.getName());
        invoice.setMerchantVatNumber(shop.getVatNumber());
        invoice.setBranch(shop.getBranch());
        invoice.setReturnPolicyText(shop.getReturnPolicy());
        invoice.setIssueDatetime(OffsetDateTime.now(Invoice.RIYADH));

        // In a real shop the payment terminal gives these, including the Card Token (PAR).
        invoice.setCustomerName(customer.getDisplayName());
        invoice.setCustomerPhone(customer.getPhone());
        invoice.setMaskedCard(customer.getMaskedCard());
        invoice.setPar(customer.getPar());

        for (Product product : productRepository.findByShopIdOrderById(shop.getId())) {
            Integer quantity = form.getQuantities().get(product.getId());
            if (quantity == null || quantity == 0) {
                continue; // empty box: not bought
            }
            if (quantity < 0 || quantity > MAX_QUANTITY) {
                throw new IllegalArgumentException("A quantity must be between 0 and " + MAX_QUANTITY + ".");
            }

            InvoiceItem item = new InvoiceItem();
            item.setNameAr(product.getNameAr());
            item.setNameEn(product.getNameEn());
            item.setQuantity(quantity);
            item.setUnitPrice(product.getUnitPrice());
            item.setVatRate(VAT_RATE);
            item.setLineTotal(product.getUnitPrice().multiply(BigDecimal.valueOf(quantity)));
            item.setSensitive(product.isSensitive());
            item.setGeneralCategory(product.getGeneralCategory());
            item.setWarrantyText(product.getWarrantyText());
            item.setInvoice(invoice);
            invoice.getItems().add(item);
        }
        if (invoice.getItems().isEmpty()) {
            throw new IllegalArgumentException("Add at least one product (type a quantity).");
        }

        // VAT is 15% of the subtotal, rounded to the nearest halala.
        BigDecimal subtotal = BigDecimal.ZERO;
        for (InvoiceItem item : invoice.getItems()) {
            subtotal = subtotal.add(item.getLineTotal());
        }
        BigDecimal vat = subtotal.multiply(VAT_RATE).divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP);
        invoice.setSubtotal(subtotal);
        invoice.setVatAmount(vat);
        invoice.setTotal(subtotal.add(vat));

        // e.g. NOOR-00012. Locale.ROOT keeps English digits, even on a computer set to Arabic.
        long count = invoiceRepository.countByShopId(shop.getId());
        invoice.setInvoiceNumber(String.format(Locale.ROOT, "%s-%05d", shop.getCode(), count + 1));

        Invoice saved = invoiceRepository.save(invoice);
        // The Hub and the backend log the same invoice number, so one sale can be followed across the logs.
        log.info("Invoice {} saved with status NEW ({} items, total {} SAR)",
                saved.getInvoiceNumber(), saved.getItems().size(), saved.getTotal());
        return saved;
    }
}
