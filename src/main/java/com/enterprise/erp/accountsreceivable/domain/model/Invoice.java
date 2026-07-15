package com.enterprise.erp.accountsreceivable.domain.model;

import java.math.BigDecimal;
import java.util.UUID;

public class Invoice {
    private final UUID id;
    private final UUID tenantId;
    private final String invoiceNumber;
    private InvoiceStatus status;
    private final BigDecimal totalAmount;
    private String rejectionReason;

    public Invoice(UUID id, UUID tenantId, String invoiceNumber, BigDecimal totalAmount) {
        this.id = id;
        this.tenantId = tenantId;
        this.invoiceNumber = invoiceNumber;
        this.totalAmount = totalAmount;
        this.status = InvoiceStatus.DRAFT;
    }

    public static Invoice reconstitute(
            UUID id,
            UUID tenantId,
            String invoiceNumber,
            BigDecimal totalAmount,
            InvoiceStatus status,
            String rejectionReason) {
        Invoice invoice = new Invoice(id, tenantId, invoiceNumber, totalAmount);
        invoice.status = status;
        invoice.rejectionReason = rejectionReason;
        return invoice;
    }

    public void approve() {
        if (this.status != InvoiceStatus.DRAFT) {
            throw new IllegalStateException("Only DRAFT invoices can transition to APPROVED.");
        }
        this.status = InvoiceStatus.APPROVED;
        this.rejectionReason = null;
    }

    public void reject(String reason) {
        if (this.status != InvoiceStatus.DRAFT) {
            throw new IllegalStateException("Only DRAFT invoices can be rejected.");
        }
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("Rejection reason is required.");
        }
        this.status = InvoiceStatus.REJECTED;
        this.rejectionReason = reason.trim();
    }

    public void voidInvoice() {
        if (this.status != InvoiceStatus.APPROVED) {
            throw new IllegalStateException("Only APPROVED invoices can be voided.");
        }
        this.status = InvoiceStatus.VOID;
    }

    public UUID getId() { return id; }
    public UUID getTenantId() { return tenantId; }
    public String getInvoiceNumber() { return invoiceNumber; }
    public InvoiceStatus getStatus() { return status; }
    public BigDecimal getTotalAmount() { return totalAmount; }
    public String getRejectionReason() { return rejectionReason; }
}
