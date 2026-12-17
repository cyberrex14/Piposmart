package transaction

import (
	"time"

	"github.com/shopspring/decimal"
)

type Order struct {
	ID          uint64          `json:"id" gorm:"primaryKey;autoIncrement"`
	OrderCode   string          `json:"order_code" gorm:"type:varchar(30);not null;uniqueIndex"`
	CustomerID  uint64          `json:"customer_id" gorm:"not null;index"`
	UserID      uint64          `json:"user_id" gorm:"not null;index"`
	OrderDate   time.Time       `json:"order_date" gorm:"not null"`
	PickupDate  *time.Time      `json:"pickup_date"`
	Subtotal    decimal.Decimal `json:"subtotal" gorm:"type:decimal(12,2);not null;default:0"`
	Discount    decimal.Decimal `json:"discount" gorm:"type:decimal(12,2);not null;default:0"`
	TotalAmount decimal.Decimal `json:"total_amount" gorm:"type:decimal(12,2);not null;default:0"`
	Notes       *string         `json:"notes" gorm:"type:text"`
	Status      string          `json:"status" gorm:"type:enum('pending','processing','ready','completed','cancelled');not null;default:pending"`

	Details         []OrderDetail        `json:"details,omitempty" gorm:"foreignKey:OrderID"`
	Payments        []Payment            `json:"payments,omitempty" gorm:"foreignKey:OrderID"`
	StatusHistories []OrderStatusHistory `json:"status_histories,omitempty" gorm:"foreignKey:OrderID"`

	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (Order) TableName() string {
	return "orders"
}

type OrderDetail struct {
	ID          uint64          `json:"id" gorm:"primaryKey;autoIncrement"`
	OrderID     uint64          `json:"order_id" gorm:"not null;index"`
	ServiceID   uint64          `json:"service_id" gorm:"not null;index"`
	ServiceName string          `json:"service_name" gorm:"type:varchar(100);not null"`
	Quantity    decimal.Decimal `json:"quantity" gorm:"type:decimal(10,2);not null"`
	Unit        string          `json:"unit" gorm:"type:enum('kg','pcs');not null"`
	UnitPrice   decimal.Decimal `json:"unit_price" gorm:"type:decimal(12,2);not null"`
	Subtotal    decimal.Decimal `json:"subtotal" gorm:"type:decimal(12,2);not null"`
	CreatedAt   time.Time       `json:"created_at"`
}

func (OrderDetail) TableName() string {
	return "order_details"
}

type Payment struct {
	ID            uint64          `json:"id" gorm:"primaryKey;autoIncrement"`
	OrderID       uint64          `json:"order_id" gorm:"not null;index"`
	PaymentCode   string          `json:"payment_code" gorm:"type:varchar(30);not null;uniqueIndex"`
	Amount        decimal.Decimal `json:"amount" gorm:"type:decimal(12,2);not null"`
	PaymentMethod string          `json:"payment_method" gorm:"type:enum('cash','transfer','qris');not null"`
	PaymentStatus string          `json:"payment_status" gorm:"type:enum('pending','success','failed');not null;default:success"`
	PaidAt        *time.Time      `json:"paid_at"`
	ReceivedBy    uint64          `json:"received_by" gorm:"not null;index"`
	CreatedAt     time.Time       `json:"created_at"`
}

func (Payment) TableName() string {
	return "payments"
}

type OrderStatusHistory struct {
	ID        uint64    `json:"id" gorm:"primaryKey;autoIncrement"`
	OrderID   uint64    `json:"order_id" gorm:"not null;index"`
	UserID    uint64    `json:"user_id" gorm:"not null;index"`
	Status    string    `json:"status" gorm:"type:enum('pending','processing','ready','completed','cancelled');not null"`
	Notes     *string   `json:"notes" gorm:"type:text"`
	CreatedAt time.Time `json:"created_at"`
}

func (OrderStatusHistory) TableName() string {
	return "order_status_histories"
}
