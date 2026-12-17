package customer

import (
	"gorm.io/gorm"
)

type Repository struct {
	db *gorm.DB
}

func NewRepository(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) FindAll() ([]Customer, error) {
	var customers []Customer

	err := r.db.Order("id DESC").Find(&customers).Error
	return customers, err
}

func (r *Repository) FindByID(id uint64) (*Customer, error) {
	var customer Customer

	err := r.db.First(&customer, id).Error
	if err != nil {
		return nil, err
	}

	return &customer, nil
}

func (r *Repository) Create(customer *Customer) error {
	return r.db.Create(customer).Error
}

func (r *Repository) Update(id uint64, data map[string]interface{}) error {
	return r.db.Model(&Customer{}).
		Where("id = ?", id).
		Updates(data).Error
}

func (r *Repository) UpdateStatus(id uint64, isActive bool) error {
	return r.db.Model(&Customer{}).
		Where("id = ?", id).
		Update("is_active", isActive).Error
}
