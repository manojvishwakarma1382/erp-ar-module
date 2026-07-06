package com.enterprise.erp.accountsreceivable.ports.in;

import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import java.util.UUID;

public interface InvoiceUseCase {
    Invoice approveInvoice(UUID tenantId, UUID invoiceId);
}
