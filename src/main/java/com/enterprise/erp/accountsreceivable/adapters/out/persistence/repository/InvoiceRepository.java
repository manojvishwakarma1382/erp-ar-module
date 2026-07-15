package com.enterprise.erp.accountsreceivable.adapters.out.persistence.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import com.enterprise.erp.accountsreceivable.adapters.out.persistence.model.InvoiceJpaEntity;


@Repository
public interface InvoiceRepository extends JpaRepository<InvoiceJpaEntity, UUID> {
    Optional<InvoiceJpaEntity> findByIdAndTenantId(UUID invoiceId, UUID tenantId);
    List<InvoiceJpaEntity> findAllByTenantId(UUID tenantId);

    // Finds a specific invoice within a specific tenant context
    Optional<InvoiceJpaEntity> findByTenantIdAndInvoiceNumber(UUID tenantId, String invoiceNumber);
    
    // Finds all invoices assigned to a particular customer
    List<InvoiceJpaEntity> findByCustomerId(UUID customerId);
}