package service

import (
	"time"

	"github.com/shopspring/decimal"
)

type Service struct {
	ID            uint64          `json:"id" gorm:"primaryKey;autoIncrement"`
	Name          string          `json:"name" gorm:"type:varchar(100);not null"`
	Description   *string         `json:"description" gorm:"type:text"`
	Price         decimal.Decimal `json:"price" gorm:"type:decimal(12,2);not null"`
	Unit          string          `json:"unit" gorm:"type:enum('kg','pcs');not null"`
	EstimatedDays uint            `json:"estimated_days" gorm:"not null;default:2"`
	IsActive      bool            `json:"is_active" gorm:"not null;default:true"`
	CreatedAt     time.Time       `json:"created_at"`
	UpdatedAt     time.Time       `json:"updated_at"`
}

func (Service) TableName() string {
	return "services"
}
