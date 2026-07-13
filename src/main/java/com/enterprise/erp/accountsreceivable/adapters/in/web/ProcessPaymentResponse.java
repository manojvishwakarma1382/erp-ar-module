package com.enterprise.erp.accountsreceivable.adapters.in.web;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import com.enterprise.erp.accountsreceivable.domain.model.PaymentAllocation;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ProcessPaymentResponse(
        UUID id,
        UUID tenantId,
        UUID entityId,
        UUID customerId,
        String paymentRef,
        String paymentMethod,
        String currency,
        BigDecimal amountTrx,
        BigDecimal amountBase,
        BigDecimal unallocatedAmount,
        Instant paymentDate,
        List<PaymentAllocationResponse> allocations
) {
    public record PaymentAllocationResponse(
            UUID id,
            UUID invoiceId,
            BigDecimal allocatedAmountTrx,
            BigDecimal allocatedAmountBase,
            Instant allocatedAt
    ) {}

    public static ProcessPaymentResponse from(Payment payment) {
        List<PaymentAllocationResponse> allocations = payment.getAllocations().stream()
                .map(ProcessPaymentResponse::toAllocationResponse)
                .toList();

        return new ProcessPaymentResponse(
                payment.getId(),
                payment.getTenantId(),
                payment.getEntityId(),
                payment.getCustomerId(),
                payment.getPaymentRef(),
                payment.getPaymentMethod(),
                payment.getCurrency(),
                payment.getAmountTrx(),
                payment.getAmountBase(),
                payment.getUnallocatedAmount(),
                payment.getPaymentDate(),
                allocations
        );
    }

    private static PaymentAllocationResponse toAllocationResponse(PaymentAllocation allocation) {
        return new PaymentAllocationResponse(
                allocation.getId(),
                allocation.getInvoiceId(),
                allocation.getAllocatedAmountTrx(),
                allocation.getAllocatedAmountBase(),
                allocation.getAllocatedAt()
        );
    }
}
