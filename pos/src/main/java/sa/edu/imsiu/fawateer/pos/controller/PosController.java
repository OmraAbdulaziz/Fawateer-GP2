package sa.edu.imsiu.fawateer.pos.controller;

import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import sa.edu.imsiu.fawateer.pos.dto.CreateInvoiceForm;
import sa.edu.imsiu.fawateer.pos.entity.Invoice;
import sa.edu.imsiu.fawateer.pos.entity.Shop;
import sa.edu.imsiu.fawateer.pos.service.InvoiceService;

/** The Mock POS page: the cash register form and the recent invoices table. */
@Controller
public class PosController {

    private final InvoiceService invoiceService;

    public PosController(InvoiceService invoiceService) {
        this.invoiceService = invoiceService;
    }

    /** Shows the products of the chosen shop (the first shop when none is chosen). */
    @GetMapping("/")
    public String page(@RequestParam(required = false) Integer shopId,
                       @RequestParam(required = false) Integer customerId,
                       Model model) {
        List<Shop> shops = invoiceService.getShops();
        Shop selectedShop = shops.get(0);
        for (Shop shop : shops) {
            if (shop.getId().equals(shopId)) {
                selectedShop = shop;
            }
        }

        model.addAttribute("shops", shops);
        model.addAttribute("selectedShop", selectedShop);
        model.addAttribute("products", invoiceService.getProducts(selectedShop.getId()));
        model.addAttribute("customers", invoiceService.getCustomers());
        model.addAttribute("selectedCustomerId", customerId);
        return "index";
    }

    @PostMapping("/invoices")
    public String createInvoice(CreateInvoiceForm form, RedirectAttributes redirect) {
        try {
            Invoice invoice = invoiceService.createInvoice(form);
            redirect.addFlashAttribute("message", "Invoice " + invoice.getInvoiceNumber() + " created for "
                    + invoice.getCustomerName() + ". Total " + invoice.getTotal() + " SAR, status NEW.");
        } catch (IllegalArgumentException e) {
            redirect.addFlashAttribute("error", e.getMessage());
        }

        // Back to the same shop and customer, so the next invoice is quick to make.
        redirect.addAttribute("shopId", form.getShopId());
        redirect.addAttribute("customerId", form.getCustomerId());
        return "redirect:/";
    }

    /** Shown in a frame on the main page that reloads itself every 2 seconds. */
    @GetMapping("/invoices/recent")
    public String recentInvoices(Model model) {
        model.addAttribute("invoices", invoiceService.getRecentInvoices());
        return "recent";
    }
}
