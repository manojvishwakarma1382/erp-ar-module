package com.enterprise.erp.accountsreceivable.adapters.in.web;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.ports.in.InvoiceUseCase;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/invoices")
public class InvoiceController {

    private final InvoiceUseCase invoiceUseCase;

    public InvoiceController(InvoiceUseCase invoiceUseCase) {
        this.invoiceUseCase = invoiceUseCase;
    }

    @PostMapping("/{id}/approve")
    public ResponseEntity<Invoice> approveInvoice(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @PathVariable("id") UUID invoiceId) {
        
        Invoice approvedInvoice = invoiceUseCase.approveInvoice(tenantId, invoiceId);
        return ResponseEntity.ok(approvedInvoice);
    }
}
