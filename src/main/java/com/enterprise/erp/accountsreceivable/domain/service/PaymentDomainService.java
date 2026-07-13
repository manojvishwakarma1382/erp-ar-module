package com.enterprise.erp.accountsreceivable.domain.service;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import com.enterprise.erp.accountsreceivable.domain.model.PaymentAllocation;
import com.enterprise.erp.accountsreceivable.ports.in.PaymentUseCase;
import com.enterprise.erp.accountsreceivable.ports.in.ProcessPaymentCommand;
import com.enterprise.erp.accountsreceivable.ports.out.PaymentRepositoryPort;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public class PaymentDomainService implements PaymentUseCase {

    private final PaymentRepositoryPort paymentRepository;

    public PaymentDomainService(PaymentRepositoryPort paymentRepository) {
        this.paymentRepository = paymentRepository;
    }

    @Override
    public Payment processAndAllocatePayment(UUID tenantId, String idempotencyKey, ProcessPaymentCommand command) {
        validateIdempotencyKey(idempotencyKey);
        validateCommand(command);

        return paymentRepository.findByTenantIdAndIdempotencyKey(tenantId, idempotencyKey)
                .orElseGet(() -> createAndSavePayment(tenantId, idempotencyKey, command));
    }

    private Payment createAndSavePayment(UUID tenantId, String idempotencyKey, ProcessPaymentCommand command) {
        Payment payment = new Payment(
                UUID.randomUUID(),
                tenantId,
                command.entityId(),
                command.customerId(),
                idempotencyKey,
                command.paymentRef(),
                command.paymentMethod(),
                command.currency(),
                command.amountTrx(),
                command.amountBase(),
                command.paymentDate()
        );

        Instant allocatedAt = Instant.now();
        for (ProcessPaymentCommand.AllocationCommand allocationCommand : command.allocations()) {
            payment.allocate(new PaymentAllocation(
                    UUID.randomUUID(),
                    allocationCommand.invoiceId(),
                    allocationCommand.allocatedAmountTrx(),
                    allocationCommand.allocatedAmountBase(),
                    allocatedAt
            ));
        }

        return paymentRepository.save(payment);
    }

    private void validateIdempotencyKey(String idempotencyKey) {
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            throw new IllegalArgumentException("Idempotency-Key header is required.");
        }
    }

    private void validateCommand(ProcessPaymentCommand command) {
        if (command.entityId() == null || command.customerId() == null) {
            throw new IllegalArgumentException("entityId and customerId are required.");
        }
        if (command.paymentRef() == null || command.paymentRef().isBlank()) {
            throw new IllegalArgumentException("paymentRef is required.");
        }
        if (command.amountTrx() == null || command.amountTrx().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("amountTrx must be greater than zero.");
        }
        if (command.amountBase() == null || command.amountBase().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("amountBase must be greater than zero.");
        }
        if (command.paymentDate() == null) {
            throw new IllegalArgumentException("paymentDate is required.");
        }
        if (command.allocations() == null) {
            throw new IllegalArgumentException("allocations are required.");
        }

        BigDecimal totalAllocated = command.allocations().stream()
                .map(ProcessPaymentCommand.AllocationCommand::allocatedAmountTrx)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        if (totalAllocated.compareTo(command.amountTrx()) > 0) {
            throw new IllegalArgumentException("Total allocated amount exceeds payment amount.");
        }
    }
}
