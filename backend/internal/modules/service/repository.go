package service

import (
	"gorm.io/gorm"
)

type Repository struct {
	db *gorm.DB
}

func NewRepository(db *gorm.DB) *Repository {
	return &Repository{db: db}
}

func (r *Repository) FindAll() ([]Service, error) {
	var services []Service

	err := r.db.Order("id DESC").Find(&services).Error
	return services, err
}

func (r *Repository) FindByID(id uint64) (*Service, error) {
	var service Service

	err := r.db.First(&service, id).Error
	if err != nil {
		return nil, err
	}

	return &service, nil
}

func (r *Repository) Create(service *Service) error {
	return r.db.Create(service).Error
}

func (r *Repository) Update(id uint64, data map[string]interface{}) error {
	return r.db.Model(&Service{}).
		Where("id = ?", id).
		Updates(data).Error
}

func (r *Repository) UpdateStatus(id uint64, isActive bool) error {
	return r.db.Model(&Service{}).
		Where("id = ?", id).
		Update("is_active", isActive).Error
}
