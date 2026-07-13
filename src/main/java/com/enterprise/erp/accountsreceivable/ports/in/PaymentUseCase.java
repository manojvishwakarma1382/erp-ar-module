package com.enterprise.erp.accountsreceivable.ports.in;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import java.util.UUID;

public interface PaymentUseCase {
    Payment processAndAllocatePayment(UUID tenantId, String idempotencyKey, ProcessPaymentCommand command);
}
