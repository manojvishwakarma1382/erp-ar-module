package com.enterprise.erp.accountsreceivable.ports.out;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface InvoiceRepositoryPort {
    Optional<Invoice> findByIdAndTenantId(UUID invoiceId, UUID tenantId);

    List<Invoice> findAllByTenantId(UUID tenantId);

    Invoice save(Invoice invoice);
}
