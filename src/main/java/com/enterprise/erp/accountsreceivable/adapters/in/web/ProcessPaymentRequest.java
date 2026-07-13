package com.enterprise.erp.accountsreceivable.adapters.in.web;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ProcessPaymentRequest(
        UUID entityId,
        UUID customerId,
        String paymentRef,
        String paymentMethod,
        String currency,
        BigDecimal amountTrx,
        BigDecimal amountBase,
        Instant paymentDate,
        List<PaymentAllocationRequest> allocations
) {
    public record PaymentAllocationRequest(
            UUID invoiceId,
            BigDecimal allocatedAmountTrx,
            BigDecimal allocatedAmountBase
    ) {}
}
