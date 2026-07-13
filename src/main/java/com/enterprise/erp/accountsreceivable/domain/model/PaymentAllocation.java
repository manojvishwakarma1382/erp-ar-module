package com.enterprise.erp.accountsreceivable.domain.model;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public class PaymentAllocation {
    private final UUID id;
    private final UUID invoiceId;
    private final BigDecimal allocatedAmountTrx;
    private final BigDecimal allocatedAmountBase;
    private final Instant allocatedAt;

    public PaymentAllocation(
            UUID id,
            UUID invoiceId,
            BigDecimal allocatedAmountTrx,
            BigDecimal allocatedAmountBase,
            Instant allocatedAt) {
        this.id = id;
        this.invoiceId = invoiceId;
        this.allocatedAmountTrx = allocatedAmountTrx;
        this.allocatedAmountBase = allocatedAmountBase;
        this.allocatedAt = allocatedAt;
    }

    public UUID getId() { return id; }
    public UUID getInvoiceId() { return invoiceId; }
    public BigDecimal getAllocatedAmountTrx() { return allocatedAmountTrx; }
    public BigDecimal getAllocatedAmountBase() { return allocatedAmountBase; }
    public Instant getAllocatedAt() { return allocatedAt; }
}
