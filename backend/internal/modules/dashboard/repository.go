package dashboard

import (
	"github.com/shopspring/decimal"
	"gorm.io/gorm"
)

type Repository struct {
	db *gorm.DB
}

func NewRepository(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

type StatusCount struct {
	Status string `json:"status"`
	Total  int64  `json:"total"`
}

type DashboardSummary struct {
	TotalRevenue      decimal.Decimal `json:"total_revenue"`
	TotalTransactions int64           `json:"total_transactions"`
	OrderStatuses     []StatusCount   `json:"order_statuses"`
}

func (r *Repository) GetSummary() (*DashboardSummary, error) {
	summary := &DashboardSummary{
		OrderStatuses: make([]StatusCount, 0),
	}

	err := r.db.Raw(`
		SELECT COALESCE(SUM(amount), 0)
		FROM payments
		WHERE payment_status = 'success'
	`).Scan(&summary.TotalRevenue).Error
	if err != nil {
		return nil, err
	}

	err = r.db.Table("orders").
		Count(&summary.TotalTransactions).Error
	if err != nil {
		return nil, err
	}

	err = r.db.Table("orders").
		Select("status, COUNT(*) AS total").
		Group("status").
		Scan(&summary.OrderStatuses).Error
	if err != nil {
		return nil, err
	}

	return summary, nil
}
