package com.enterprise.erp.accountsreceivable.adapters.out.persistence;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.adapters.out.persistence.repository.InvoiceRepository;
import com.enterprise.erp.accountsreceivable.ports.out.InvoiceRepositoryPort;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import com.enterprise.erp.accountsreceivable.adapters.out.persistence.model.InvoiceJpaEntity;
@Component
public class InvoicePersistenceAdapter implements InvoiceRepositoryPort {


    private InvoiceRepository invoiceRepository;
    @Autowired
    private InvoicePersistenceMapper invoicePersistenceMapper;
    
    public InvoicePersistenceAdapter(InvoiceRepository invoiceRepository, InvoicePersistenceMapper invoicePersistenceMapper) {
        this.invoiceRepository = invoiceRepository;
        this.invoicePersistenceMapper = invoicePersistenceMapper;
    }
    
   
    @Override
    public Optional<Invoice> findByIdAndTenantId(UUID invoiceId, UUID tenantId) {
        InvoiceJpaEntity invoiceJpaEntity = invoiceRepository.getReferenceById(invoiceId);
        Invoice invoice = invoicePersistenceMapper.toDomain(invoiceJpaEntity);
        

        if (invoice == null || !invoice.getTenantId().equals(tenantId)) {
            return Optional.empty();
        }
        return Optional.of(invoice);
    }

    @Override
    public List<Invoice> findAllByTenantId(UUID tenantId) {
                
        return  invoicePersistenceMapper.toDomainList(
            invoiceRepository.findAllByTenantId(tenantId));
    }

    @Override
    public Invoice save(Invoice invoice) {
        //invoices.put(invoice.getId(), invoice);
         invoiceRepository.save(
            invoicePersistenceMapper.toJpaEntity(invoice)
        );
        return invoice;
    }
}
