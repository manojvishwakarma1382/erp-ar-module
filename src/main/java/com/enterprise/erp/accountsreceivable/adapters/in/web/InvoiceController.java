package com.enterprise.erp.accountsreceivable.adapters.in.web;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.ports.in.CreateInvoiceCommand;
import com.enterprise.erp.accountsreceivable.ports.in.InvoiceUseCase;
import java.net.URI;
import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/invoices")
public class InvoiceController {

    private final InvoiceUseCase invoiceUseCase;

    public InvoiceController(InvoiceUseCase invoiceUseCase) {
        this.invoiceUseCase = invoiceUseCase;
    }

    @PostMapping
    public ResponseEntity<Invoice> createInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @RequestBody CreateInvoiceRequest request) {

        Invoice createdInvoice = invoiceUseCase.createInvoice(
                tenantId,
                new CreateInvoiceCommand(request.invoiceNumber(), request.totalAmount())
        );

        return ResponseEntity
                .created(URI.create("/api/v1/invoices/" + createdInvoice.getId()))
                .body(createdInvoice);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Invoice> viewInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @PathVariable("id") UUID invoiceId) {

        Invoice invoice = invoiceUseCase.viewInvoice(tenantId, invoiceId);
        return ResponseEntity.ok(invoice);
    }

    @GetMapping
    public ResponseEntity<List<Invoice>> listInvoices(
            @RequestHeader("X-Tenant-ID") UUID tenantId) {

        List<Invoice> invoices = invoiceUseCase.listInvoices(tenantId);
        return ResponseEntity.ok(invoices);
    }

    @PostMapping("/{id}/approve")
    public ResponseEntity<Invoice> approveInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @PathVariable("id") UUID invoiceId) {

        Invoice approvedInvoice = invoiceUseCase.approveInvoice(tenantId, invoiceId);
        return ResponseEntity.ok(approvedInvoice);
    }

    @PostMapping("/{id}/reject")
    public ResponseEntity<Invoice> rejectInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @PathVariable("id") UUID invoiceId,
            @RequestBody RejectInvoiceRequest request) {

        Invoice rejectedInvoice = invoiceUseCase.rejectInvoice(tenantId, invoiceId, request.reason());
        return ResponseEntity.ok(rejectedInvoice);
    }

    @PostMapping("/{id}/void")
    public ResponseEntity<Invoice> voidInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @PathVariable("id") UUID invoiceId) {

        Invoice voidedInvoice = invoiceUseCase.voidInvoice(tenantId, invoiceId);
        return ResponseEntity.ok(voidedInvoice);
    }
}
