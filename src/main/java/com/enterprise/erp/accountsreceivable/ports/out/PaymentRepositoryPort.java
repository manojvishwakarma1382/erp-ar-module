package com.enterprise.erp.accountsreceivable.ports.out;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import java.util.Optional;
import java.util.UUID;

public interface PaymentRepositoryPort {
    Optional<Payment> findByTenantIdAndIdempotencyKey(UUID tenantId, String idempotencyKey);
    Payment save(Payment payment);
}
