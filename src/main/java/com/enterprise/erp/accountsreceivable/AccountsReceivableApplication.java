package com.enterprise.erp.accountsreceivable;

import com.enterprise.erp.accountsreceivable.domain.service.InvoiceDomainService;
import com.enterprise.erp.accountsreceivable.ports.in.InvoiceUseCase;
import com.enterprise.erp.accountsreceivable.ports.out.InvoiceRepositoryPort;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class AccountsReceivableApplication {

    public static void main(String[] args) {
        SpringApplication.run(AccountsReceivableApplication.class, args);
    }

    // Wiring the core domain service manually to keep it decoupled from @Service
    @Bean
    public InvoiceUseCase invoiceUseCase(InvoiceRepositoryPort port) {
        return new InvoiceDomainService(port);
    }
}
