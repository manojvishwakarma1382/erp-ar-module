package com.enterprise.erp.accountsreceivable.adapters.in.web;

import java.math.BigDecimal;

public record CreateInvoiceRequest(
        String invoiceNumber,
        BigDecimal totalAmount
) {}
