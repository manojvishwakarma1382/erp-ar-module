package com.enterprise.erp.accountsreceivable.domain.model;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

public class Payment {
    private final UUID id;
    private final UUID tenantId;
    private final UUID entityId;
    private final UUID customerId;
    private final String idempotencyKey;
    private final String paymentRef;
    private final String paymentMethod;
    private final String currency;
    private final BigDecimal amountTrx;
    private final BigDecimal amountBase;
    private BigDecimal unallocatedAmount;
    private final Instant paymentDate;
    private final List<PaymentAllocation> allocations = new ArrayList<>();

    public Payment(
            UUID id,
            UUID tenantId,
            UUID entityId,
            UUID customerId,
            String idempotencyKey,
            String paymentRef,
            String paymentMethod,
            String currency,
            BigDecimal amountTrx,
            BigDecimal amountBase,
            Instant paymentDate) {
        this.id = id;
        this.tenantId = tenantId;
        this.entityId = entityId;
        this.customerId = customerId;
        this.idempotencyKey = idempotencyKey;
        this.paymentRef = paymentRef;
        this.paymentMethod = paymentMethod;
        this.currency = currency;
        this.amountTrx = amountTrx;
        this.amountBase = amountBase;
        this.unallocatedAmount = amountTrx;
        this.paymentDate = paymentDate;
    }

    public void allocate(PaymentAllocation allocation) {
        if (allocation.getAllocatedAmountTrx().compareTo(unallocatedAmount) > 0) {
            throw new IllegalArgumentException("Allocation exceeds unallocated payment amount.");
        }
        unallocatedAmount = unallocatedAmount.subtract(allocation.getAllocatedAmountTrx());
        allocations.add(allocation);
    }

    public UUID getId() { return id; }
    public UUID getTenantId() { return tenantId; }
    public UUID getEntityId() { return entityId; }
    public UUID getCustomerId() { return customerId; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public String getPaymentRef() { return paymentRef; }
    public String getPaymentMethod() { return paymentMethod; }
    public String getCurrency() { return currency; }
    public BigDecimal getAmountTrx() { return amountTrx; }
    public BigDecimal getAmountBase() { return amountBase; }
    public BigDecimal getUnallocatedAmount() { return unallocatedAmount; }
    public Instant getPaymentDate() { return paymentDate; }
    public List<PaymentAllocation> getAllocations() { return Collections.unmodifiableList(allocations); }
}
