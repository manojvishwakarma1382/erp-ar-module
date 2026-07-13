package com.enterprise.erp.accountsreceivable.adapters.out.persistence;

import com.enterprise.erp.accountsreceivable.domain.model.Payment;
import com.enterprise.erp.accountsreceivable.ports.out.PaymentRepositoryPort;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.stereotype.Component;

@Component
public class PaymentPersistenceAdapter implements PaymentRepositoryPort {

    private final Map<String, Payment> idempotencyIndex = new ConcurrentHashMap<>();

    @Override
    public Optional<Payment> findByTenantIdAndIdempotencyKey(UUID tenantId, String idempotencyKey) {
        return Optional.ofNullable(idempotencyIndex.get(indexKey(tenantId, idempotencyKey)));
    }

    @Override
    public Payment save(Payment payment) {
        idempotencyIndex.put(indexKey(payment.getTenantId(), payment.getIdempotencyKey()), payment);
        return payment;
    }

    private String indexKey(UUID tenantId, String idempotencyKey) {
        return tenantId + ":" + idempotencyKey;
    }
}
