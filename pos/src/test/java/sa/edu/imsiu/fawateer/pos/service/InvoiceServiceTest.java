package sa.edu.imsiu.fawateer.pos.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import sa.edu.imsiu.fawateer.pos.dto.CreateInvoiceForm;
import sa.edu.imsiu.fawateer.pos.entity.DemoCustomer;
import sa.edu.imsiu.fawateer.pos.entity.Invoice;
import sa.edu.imsiu.fawateer.pos.entity.Product;
import sa.edu.imsiu.fawateer.pos.entity.Shop;
import sa.edu.imsiu.fawateer.pos.repository.DemoCustomerRepository;
import sa.edu.imsiu.fawateer.pos.repository.InvoiceRepository;
import sa.edu.imsiu.fawateer.pos.repository.ProductRepository;
import sa.edu.imsiu.fawateer.pos.repository.ShopRepository;

/** Creating an invoice: totals with 15% VAT, and forms that must be refused. No database: the repositories are faked. */
class InvoiceServiceTest {

    private static final Shop NOOR = new Shop(1, "NOOR", "Noor Electronics", "310245678900003", "Riyadh - Al Olaya", null);
    private static final DemoCustomer OMAR =
            new DemoCustomer(1, "Omar Alsalamah", "0501234567", "4847 **** **** 1029", "V0010ADAC97EOZDKO99OE8U1H8IFV");
    private static final Product HEADPHONES =
            new Product(10, 1, "سماعات", "Headphones", new BigDecimal("49.99"), false, null, "ضمان سنة / 1-year warranty");
    private static final Product CABLE = new Product(11, 1, "كيبل", "Cable", new BigDecimal("10.00"), false, null, null);

    private final ShopRepository shopRepository = mock(ShopRepository.class);
    private final ProductRepository productRepository = mock(ProductRepository.class);
    private final DemoCustomerRepository demoCustomerRepository = mock(DemoCustomerRepository.class);
    private final InvoiceRepository invoiceRepository = mock(InvoiceRepository.class);
    private final InvoiceService invoiceService =
            new InvoiceService(shopRepository, productRepository, demoCustomerRepository, invoiceRepository);

    @BeforeEach
    void fakeTheDatabase() {
        when(shopRepository.findById(1)).thenReturn(Optional.of(NOOR));
        when(demoCustomerRepository.findById(1)).thenReturn(Optional.of(OMAR));
        when(productRepository.findByShopIdOrderById(1)).thenReturn(List.of(HEADPHONES, CABLE));
        when(invoiceRepository.countByShopId(1)).thenReturn(4L); // Noor already has 4 invoices
        when(invoiceRepository.save(any())).thenAnswer(call -> call.getArgument(0));
    }

    @Test
    void totalsIncludeVatOf15PercentRoundedToTheHalala() {
        // 2 x 49.99 + 1 x 10.00
        Invoice invoice = invoiceService.createInvoice(form(Map.of(10, 2, 11, 1)));

        assertThat(invoice.getSubtotal()).isEqualByComparingTo("109.98");
        assertThat(invoice.getVatAmount()).isEqualByComparingTo("16.50"); // 16.497 rounded
        assertThat(invoice.getTotal()).isEqualByComparingTo("126.48");
        assertThat(invoice.getItems()).hasSize(2);
        assertThat(invoice.getStatus()).isEqualTo(Invoice.Status.NEW);   // waiting for the Hub
        assertThat(invoice.getInvoiceNumber()).isEqualTo("NOOR-00005");
        assertThat(invoice.getPar()).isEqualTo(OMAR.getPar());           // the Card Token from the "terminal"
        assertThat(invoice.getItems().get(0).getWarrantyText()).isEqualTo("ضمان سنة / 1-year warranty");
    }

    @Test
    void invoiceWithoutItemsOrWithNegativeQuantityIsRefused() {
        assertThatThrownBy(() -> invoiceService.createInvoice(form(Map.of())))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("at least one product");

        assertThatThrownBy(() -> invoiceService.createInvoice(form(Map.of(10, -1))))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("between 0 and 99");

        verify(invoiceRepository, never()).save(any()); // nothing was saved
    }

    private static CreateInvoiceForm form(Map<Integer, Integer> quantities) {
        CreateInvoiceForm form = new CreateInvoiceForm();
        form.setShopId(1);
        form.setCustomerId(1);
        form.setQuantities(new HashMap<>(quantities));
        return form;
    }
}
