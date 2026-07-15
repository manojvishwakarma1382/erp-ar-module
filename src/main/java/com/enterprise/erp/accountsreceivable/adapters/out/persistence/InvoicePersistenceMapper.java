package com.enterprise.erp.accountsreceivable.adapters.out.persistence;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import java.util.List;
import com.enterprise.erp.accountsreceivable.domain.model.Invoice;
import com.enterprise.erp.accountsreceivable.adapters.out.persistence.model.InvoiceJpaEntity;

@Mapper(componentModel = "spring") // Makes the mapper a Spring-injectable bean
public interface InvoicePersistenceMapper {

    // Domain -> JPA Entity
    InvoiceJpaEntity toJpaEntity(Invoice domainInvoice);

    // JPA Entity -> Domain
    Invoice toDomain(InvoiceJpaEntity jpaEntity);

    // MapStruct automatically generates a loop calling toDomain() for each item
    List<Invoice> toDomainList(List<InvoiceJpaEntity> jpaEntities);
}