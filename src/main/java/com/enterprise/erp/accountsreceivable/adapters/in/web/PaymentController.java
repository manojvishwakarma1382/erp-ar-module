package com.enterprise.erp.accountsreceivable.adapters.in.web;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import com.enterprise.erp.accountsreceivable.ports.in.PaymentUseCase;
import com.enterprise.erp.accountsreceivable.ports.in.ProcessPaymentCommand;
import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/payments")
public class PaymentController {

    private final PaymentUseCase paymentUseCase;

    public PaymentController(PaymentUseCase paymentUseCase) {
        this.paymentUseCase = paymentUseCase;
    }

    @PostMapping
    public ResponseEntity<ProcessPaymentResponse> processAndAllocatePayment(
            @RequestHeader("X-Tenant-ID") UUID tenantId,
            @RequestHeader("Idempotency-Key") String idempotencyKey,
            @RequestBody ProcessPaymentRequest request) {

        Payment payment = paymentUseCase.processAndAllocatePayment(
                tenantId,
                idempotencyKey,
                toCommand(request)
        );

        return ResponseEntity.ok(ProcessPaymentResponse.from(payment));
    }

    private ProcessPaymentCommand toCommand(ProcessPaymentRequest request) {
        List<ProcessPaymentCommand.AllocationCommand> allocations = request.allocations() == null
                ? List.of()
                : request.allocations().stream()
                        .map(allocation -> new ProcessPaymentCommand.AllocationCommand(
                                allocation.invoiceId(),
                                allocation.allocatedAmountTrx(),
                                allocation.allocatedAmountBase()
                        ))
                        .toList();

        return new ProcessPaymentCommand(
                request.entityId(),
                request.customerId(),
                request.paymentRef(),
                request.paymentMethod(),
                request.currency(),
                request.amountTrx(),
                request.amountBase(),
                request.paymentDate(),
                allocations
        );
    }
}
