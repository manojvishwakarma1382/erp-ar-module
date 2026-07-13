package com.enterprise.erp.accountsreceivable.ports.in;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ProcessPaymentCommand(
        UUID entityId,
        UUID customerId,
        String paymentRef,
        String paymentMethod,
        String currency,
        BigDecimal amountTrx,
        BigDecimal amountBase,
        Instant paymentDate,
        List<AllocationCommand> allocations
) {
    public record AllocationCommand(
            UUID invoiceId,
            BigDecimal allocatedAmountTrx,
            BigDecimal allocatedAmountBase
    ) {}
}
