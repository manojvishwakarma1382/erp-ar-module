package com.enterprise.erp.accountsreceivable.domain.service;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.ports.in.CreateInvoiceCommand;
import com.enterprise.erp.accountsreceivable.ports.in.InvoiceUseCase;
import com.enterprise.erp.accountsreceivable.ports.out.InvoiceRepositoryPort;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;

@Service
public class InvoiceDomainService implements InvoiceUseCase {

    private final InvoiceRepositoryPort invoiceRepository;

    public InvoiceDomainService(InvoiceRepositoryPort invoiceRepository) {
        this.invoiceRepository = invoiceRepository;
    }

    @Override
    public Invoice createInvoice(UUID tenantId, CreateInvoiceCommand command) {
        validateCreateCommand(command);

        Invoice invoice = new Invoice(
                UUID.randomUUID(),
                tenantId,
                command.invoiceNumber().trim(),
                command.totalAmount()
        );

        return invoiceRepository.save(invoice);
    }

    @Override
    public Invoice viewInvoice(UUID tenantId, UUID invoiceId) {
        return findInvoiceOrThrow(tenantId, invoiceId);
    }

    @Override
    public List<Invoice> listInvoices(UUID tenantId) {
        if (tenantId == null) {
            throw new IllegalArgumentException("tenantId is required.");
        }
        return invoiceRepository.findAllByTenantId(tenantId);
    }

    @Override
    public Invoice approveInvoice(UUID tenantId, UUID invoiceId) {
        Invoice invoice = findInvoiceOrThrow(tenantId, invoiceId);

        invoice.approve();
        // GeneralLedgerPort.post(...) would go here

        return invoiceRepository.save(invoice);
    }

    @Override
    public Invoice rejectInvoice(UUID tenantId, UUID invoiceId, String reason) {
        Invoice invoice = findInvoiceOrThrow(tenantId, invoiceId);

        invoice.reject(reason);

        return invoiceRepository.save(invoice);
    }

    @Override
    public Invoice voidInvoice(UUID tenantId, UUID invoiceId) {
        Invoice invoice = findInvoiceOrThrow(tenantId, invoiceId);

        invoice.voidInvoice();
        // GeneralLedgerPort.reverse(...) would go here

        return invoiceRepository.save(invoice);
    }

    private Invoice findInvoiceOrThrow(UUID tenantId, UUID invoiceId) {
        if (tenantId == null || invoiceId == null) {
            throw new IllegalArgumentException("tenantId and invoiceId are required.");
        }

        return invoiceRepository.findByIdAndTenantId(invoiceId, tenantId)
                .orElseThrow(() -> new IllegalArgumentException("Invoice not found or access denied."));
    }

    private void validateCreateCommand(CreateInvoiceCommand command) {
        if (command.invoiceNumber() == null || command.invoiceNumber().isBlank()) {
            throw new IllegalArgumentException("invoiceNumber is required.");
        }
        if (command.totalAmount() == null || command.totalAmount().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("totalAmount must be greater than zero.");
        }
    }
}
