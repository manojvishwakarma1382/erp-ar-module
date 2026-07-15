package com.enterprise.erp.accountsreceivable.adapters.out.persistence.model;


import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;
import jakarta.persistence.Id;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Column;
import jakarta.persistence.PrePersist;
import jakarta.persistence.UniqueConstraint;
import java.time.OffsetDateTime;


@Entity
// Explicitly map to your specific schema and table name
@Table(
    name = "invoice", 
/*    schema = "erp_db",*/
    uniqueConstraints = {
        @UniqueConstraint(name = "uq_invoice_tenant_invoice_number", columnNames = {"tenant_id", "invoice_number"})
    }
)
public class InvoiceJpaEntity {

    @Id
    @GeneratedValue
    @UuidGenerator // Generates the UUID on save
    @Column(name = "id", updatable = false, nullable = false)
    private UUID id;

    // Mapping these as raw UUID fields. If you eventually create Tenant/Entity/Customer 
    // classes, you can replace these with @ManyToOne mappings.
    @Column(name = "tenant_id", nullable = false)
    private UUID tenantId;

    @Column(name = "entity_id", nullable = false)
    private UUID entityId;

    @Column(name = "customer_id", nullable = false)
    private UUID customerId;

    @Column(name = "invoice_number", length = 50, nullable = false)
    private String invoiceNumber;

    @Column(name = "status", length = 50, nullable = false)
    private String status;

    @Column(name = "trx_currency", length = 3, nullable = false)
    private String trxCurrency;

    // Numeric mapping with precise scale and precision matching your NUMERIC(19, 4)
    @Column(name = "total_trx_amount", precision = 19, scale = 4, nullable = false)
    private BigDecimal totalTrxAmount;

    @Column(name = "total_base_amount", precision = 19, scale = 4, nullable = false)
    private BigDecimal totalBaseAmount;

    @Column(name = "outstanding_balance", precision = 19, scale = 4, nullable = false)
    private BigDecimal outstandingBalance;

    // OffsetDateTime maps seamlessly to PostgreSQL's TIMESTAMPTZ (timezone-aware)
    @Column(name = "issue_date", nullable = false)
    private OffsetDateTime issueDate;

    @Column(name = "due_date", nullable = false)
    private OffsetDateTime dueDate;

    // Default Constructor
    public InvoiceJpaEntity() {}

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getTenantId() { return tenantId; }
    public void setTenantId(UUID tenantId) { this.tenantId = tenantId; }

    public UUID getEntityId() { return entityId; }
    public void setEntityId(UUID entityId) { this.entityId = entityId; }

    public UUID getCustomerId() { return customerId; }
    public void setCustomerId(UUID customerId) { this.customerId = customerId; }

    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getTrxCurrency() { return trxCurrency; }
    public void setTrxCurrency(String trxCurrency) { this.trxCurrency = trxCurrency; }

    public BigDecimal getTotalTrxAmount() { return totalTrxAmount; }
    public void setTotalTrxAmount(BigDecimal totalTrxAmount) { this.totalTrxAmount = totalTrxAmount; }

    public BigDecimal getTotalBaseAmount() { return totalBaseAmount; }
    public void setTotalBaseAmount(BigDecimal totalBaseAmount) { this.totalBaseAmount = totalBaseAmount; }

    public BigDecimal getOutstandingBalance() { return outstandingBalance; }
    public void setOutstandingBalance(BigDecimal outstandingBalance) { this.outstandingBalance = outstandingBalance; }

    public OffsetDateTime getIssueDate() { return issueDate; }
    public void setIssueDate(OffsetDateTime issueDate) { this.issueDate = issueDate; }

    public OffsetDateTime getDueDate() { return dueDate; }
    public void setDueDate(OffsetDateTime dueDate) { this.dueDate = dueDate; }

}
