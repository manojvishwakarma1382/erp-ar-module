package com.enterprise.erp.accountsreceivable.ports.in;

import java.math.BigDecimal;

public record CreateInvoiceCommand(
        String invoiceNumber,
        BigDecimal totalAmount
) {}
