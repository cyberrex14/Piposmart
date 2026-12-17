package transaction

import (
	"github.com/shopspring/decimal"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
	customermodule "pipo/backend/internal/modules/customer"
	servicemodule "pipo/backend/internal/modules/service"
)

type Repository struct {
	db *gorm.DB
}

func NewRepository(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

// Menjalankan beberapa operasi database secara atomik.
func (r *Repository) Transaction(fn func(tx *gorm.DB) error) error {
	return r.db.Transaction(fn)
}

// Mengunci order selama transaksi.
func (r *Repository) FindOrderForUpdate(tx *gorm.DB, id uint64) (*Order, error) {
	var order Order

	err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).
		First(&order, id).Error

	if err != nil {
		return nil, err
	}

	return &order, nil
}

// Mengambil order beserta relasinya.
func (r *Repository) FindOrderByID(id uint64) (*Order, error) {
	var order Order

	err := r.db.
		Preload("Details").
		Preload("Payments").
		Preload("StatusHistories").
		First(&order, id).Error

	if err != nil {
		return nil, err
	}

	return &order, nil
}

// Mengambil seluruh order.
func (r *Repository) FindAllOrders() ([]Order, error) {
	var orders []Order

	err := r.db.Order("created_at DESC").Find(&orders).Error
	return orders, err
}

// Menyimpan order.
func (r *Repository) CreateOrder(tx *gorm.DB, order *Order) error {
	return tx.Create(order).Error
}

// Menyimpan detail order.
func (r *Repository) CreateOrderDetails(tx *gorm.DB, details []OrderDetail) error {
	return tx.Create(&details).Error
}

// Menyimpan pembayaran.
func (r *Repository) CreatePayment(tx *gorm.DB, payment *Payment) error {
	return tx.Create(payment).Error
}

// Menyimpan riwayat status.
func (r *Repository) CreateStatusHistory(tx *gorm.DB, history *OrderStatusHistory) error {
	return tx.Create(history).Error
}

// Memastikan pelanggan aktif.
func (r *Repository) FindActiveCustomer(tx *gorm.DB, id uint64) (*customermodule.Customer, error) {
	var customer customermodule.Customer

	err := tx.Where("id = ? AND is_active = ?", id, true).
		First(&customer).Error

	if err != nil {
		return nil, err
	}

	return &customer, nil
}

// Memastikan layanan aktif.
func (r *Repository) FindActiveService(tx *gorm.DB, id uint64) (*servicemodule.Service, error) {
	var service servicemodule.Service

	err := tx.Where("id = ? AND is_active = ?", id, true).
		First(&service).Error

	if err != nil {
		return nil, err
	}

	return &service, nil
}

// Menghitung total pembayaran yang berhasil.
func (r *Repository) GetSuccessfulPaymentTotal(tx *gorm.DB, orderID uint64) (decimal.Decimal, error) {
	var total decimal.Decimal

	err := tx.Model(&Payment{}).
		Select("COALESCE(SUM(amount), 0)").
		Where("order_id = ? AND payment_status = ?", orderID, "success").
		Scan(&total).Error

	return total, err
}
