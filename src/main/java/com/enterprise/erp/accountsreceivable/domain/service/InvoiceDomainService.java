package com.enterprise.erp.accountsreceivable.domain.service;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.ports.in.InvoiceUseCase;
import com.enterprise.erp.accountsreceivable.ports.out.InvoiceRepositoryPort;
import java.util.UUID;

public class InvoiceDomainService implements InvoiceUseCase {

    private final InvoiceRepositoryPort invoiceRepository;

    public InvoiceDomainService(InvoiceRepositoryPort invoiceRepository) {
        this.invoiceRepository = invoiceRepository;
    }

    @Override
    public Invoice approveInvoice(UUID tenantId, UUID invoiceId) {
        Invoice invoice = invoiceRepository.findByIdAndTenantId(invoiceId, tenantId)
                .orElseThrow(() -> new IllegalArgumentException("Invoice not found or access denied."));
        
        invoice.approve();
        // GeneralLedgerPort.post(...) would go here
        
        return invoiceRepository.save(invoice);
    }
}
