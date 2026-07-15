package com.enterprise.erp.accountsreceivable.ports.in;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import java.util.List;
import java.util.UUID;

public interface InvoiceUseCase {
    Invoice createInvoice(UUID tenantId, CreateInvoiceCommand command);

    Invoice viewInvoice(UUID tenantId, UUID invoiceId);

    List<Invoice> listInvoices(UUID tenantId);

    Invoice approveInvoice(UUID tenantId, UUID invoiceId);

    Invoice rejectInvoice(UUID tenantId, UUID invoiceId, String reason);

    Invoice voidInvoice(UUID tenantId, UUID invoiceId);
}
