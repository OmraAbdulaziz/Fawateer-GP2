package sa.edu.imsiu.fawateer.hub.controller;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.hub.entity.HubInvoice;
import sa.edu.imsiu.fawateer.hub.service.HubService;

/** The Hub's read-only status pages. */
@Controller
public class StatusController {

    private final HubService hubService;

    public StatusController(HubService hubService) {
        this.hubService = hubService;
    }

    @GetMapping("/")
    public String deliveryLog(Model model) {
        model.addAttribute("deliveries", hubService.getRecentDeliveries());
        return "status";
    }

    /** One invoice: what the Hub received from the shop, and exactly what it sent to Fawateer. */
    @GetMapping("/invoices/{id}")
    public String delivery(@PathVariable long id, Model model) {
        HubInvoice delivery = hubService.getDelivery(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        model.addAttribute("delivery", delivery);
        model.addAttribute("posInvoice", hubService.getPosInvoice(delivery.getPosInvoiceId()).orElse(null));
        model.addAttribute("posItems", hubService.getPosItems(delivery.getPosInvoiceId()));
        model.addAttribute("sentJson", hubService.jsonForDisplay(delivery.getSentPayload()));
        return "invoice";
    }

    /** The registered cards; the page shows only the first characters of each key. */
    @GetMapping("/keys")
    public String keys(Model model) {
        model.addAttribute("cards", hubService.getRegisteredCards());
        return "keys";
    }
}
