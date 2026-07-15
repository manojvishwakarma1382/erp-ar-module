package com.enterprise.erp.accountsreceivable.adapters.out.persistence.model;

import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.persistence.Column;
import jakarta.persistence.Id;
import jakarta.persistence.GeneratedValue;
import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(
    name = "payment", 
/*    schema = "erp_db",*/
    uniqueConstraints = {
        @UniqueConstraint(name = "uq_payment_tenant_payment_ref", columnNames = {"tenant_id", "payment_ref"})
    }/*,
   indexes = {
        @Index(name = "idx_payment_tenant_id", columnList = "tenant_id"),
        @Index(name = "idx_payment_entity_id", columnList = "entity_id"),
        @Index(name = "idx_payment_customer_id", columnList = "customer_id")
    }*/
)
public class PaymentJpaEntity {

    @Id
    @GeneratedValue
    @UuidGenerator // Generates an RFC 4122 compliant UUID automatically
    @Column(name = "id", updatable = false, nullable = false)
    private UUID id;

    @Column(name = "tenant_id", nullable = false)
    private UUID tenantId;

    @Column(name = "entity_id", nullable = false)
    private UUID entityId;

    @Column(name = "customer_id", nullable = false)
    private UUID customerId;

    @Column(name = "payment_ref", length = 100, nullable = false)
    private String paymentRef;

    @Column(name = "payment_method", length = 50, nullable = false)
    private String paymentMethod;

    @Column(name = "currency", length = 3, nullable = false)
    private String currency;

    @Column(name = "amount_trx", precision = 19, scale = 4, nullable = false)
    private BigDecimal amountTrx;

    @Column(name = "amount_base", precision = 19, scale = 4, nullable = false)
    private BigDecimal amountBase;

    @Column(name = "unallocated_amount", precision = 19, scale = 4, nullable = false)
    private BigDecimal unallocatedAmount;

    // OffsetDateTime perfectly matches PostgreSQL's TIMESTAMPTZ 
    @Column(name = "payment_date", nullable = false)
    private OffsetDateTime paymentDate;

    // Default Constructor
    public PaymentJpaEntity() {}

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getTenantId() { return tenantId; }
    public void setTenantId(UUID tenantId) { this.tenantId = tenantId; }

    public UUID getEntityId() { return entityId; }
    public void setEntityId(UUID entityId) { this.entityId = entityId; }

    public UUID getCustomerId() { return customerId; }
    public void setCustomerId(UUID customerId) { this.customerId = customerId; }

    public String getPaymentRef() { return paymentRef; }
    public void setPaymentRef(String paymentRef) { this.paymentRef = paymentRef; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }

    public BigDecimal getAmountTrx() { return amountTrx; }
    public void setAmountTrx(BigDecimal amountTrx) { this.amountTrx = amountTrx; }

    public BigDecimal getAmountBase() { return amountBase; }
    public void setAmountBase(BigDecimal amountBase) { this.amountBase = amountBase; }

    public BigDecimal getUnallocatedAmount() { return unallocatedAmount; }
    public void setUnallocatedAmount(BigDecimal unallocatedAmount) { this.unallocatedAmount = unallocatedAmount; }

    public OffsetDateTime getPaymentDate() { return paymentDate; }
    public void setPaymentDate(OffsetDateTime paymentDate) { this.paymentDate = paymentDate; }
}