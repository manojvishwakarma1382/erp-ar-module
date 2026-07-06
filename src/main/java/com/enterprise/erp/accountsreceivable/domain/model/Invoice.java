package com.enterprise.erp.accountsreceivable.domain.model;

import java.math.BigDecimal;
import java.util.UUID;

public class Invoice {
    private final UUID id;
    private final UUID tenantId;
    private final String invoiceNumber;
    private InvoiceStatus status;
    private final BigDecimal totalAmount;

    public Invoice(UUID id, UUID tenantId, String invoiceNumber, BigDecimal totalAmount) {
        this.id = id;
        this.tenantId = tenantId;
        this.invoiceNumber = invoiceNumber;
        this.totalAmount = totalAmount;
        this.status = InvoiceStatus.DRAFT;
    }

    public void approve() {
        if (this.status != InvoiceStatus.DRAFT) {
            throw new IllegalStateException("Only DRAFT invoices can transition to APPROVED.");
        }
        this.status = InvoiceStatus.APPROVED;
    }

    // Getters
    public UUID getId() { return id; }
    public UUID getTenantId() { return tenantId; }
    public String getInvoiceNumber() { return invoiceNumber; }
    public InvoiceStatus getStatus() { return status; }
    public BigDecimal getTotalAmount() { return totalAmount; }
}
