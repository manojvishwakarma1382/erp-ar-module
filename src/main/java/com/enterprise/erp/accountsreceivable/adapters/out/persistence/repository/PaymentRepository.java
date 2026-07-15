package com.enterprise.erp.accountsreceivable.adapters.out.persistence.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.math.BigDecimal;
import com.enterprise.erp.accountsreceivable.adapters.out.persistence.model.PaymentJpaEntity;

@Repository
public interface PaymentRepository extends JpaRepository<PaymentJpaEntity, UUID> {
  

    // Finds a unique payment record using the composite tenant + reference boundary
    Optional<PaymentJpaEntity> findByTenantIdAndPaymentRef(UUID tenantId, String paymentRef);
    
    // Finds all payments for a specific customer across a specific corporate entity
    List<PaymentJpaEntity> findByTenantIdAndEntityIdAndCustomerId(UUID tenantId, UUID entityId, UUID customerId);

    // Finds payments that still have funds left to allocate (unallocated_amount > 0)
    List<PaymentJpaEntity> findByTenantIdAndCustomerIdAndUnallocatedAmountGreaterThan(UUID tenantId, UUID customerId, BigDecimal zero);
}
