package customer

import (
	"errors"
	"strings"

	"gorm.io/gorm"
)

var (
	ErrCustomerNotFound = errors.New("customer tidak ditemukan")
	ErrInvalidCustomer  = errors.New("data customer tidak valid")
)

type Service struct {
	repository *Repository
}

func NewService(repository *Repository) *Service {
	return &Service{repository: repository}
}

func (s *Service) GetAll() ([]Customer, error) {
	return s.repository.FindAll()
}

func (s *Service) GetByID(id uint64) (*Customer, error) {
	customer, err := s.repository.FindByID(id)

	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrCustomerNotFound
	}

	return customer, err
}

func (s *Service) Create(customer *Customer) error {
	customer.Name = strings.TrimSpace(customer.Name)
	customer.Phone = strings.TrimSpace(customer.Phone)

	if customer.Name == "" || customer.Phone == "" {
		return ErrInvalidCustomer
	}

	if len(customer.Name) > 100 || len(customer.Phone) > 20 {
		return ErrInvalidCustomer
	}

	return s.repository.Create(customer)
}

func (s *Service) Update(id uint64, customer *Customer) error {
	customer.Name = strings.TrimSpace(customer.Name)
	customer.Phone = strings.TrimSpace(customer.Phone)

	if customer.Name == "" || customer.Phone == "" {
		return ErrInvalidCustomer
	}

	if len(customer.Name) > 100 || len(customer.Phone) > 20 {
		return ErrInvalidCustomer
	}

	_, err := s.GetByID(id)
	if err != nil {
		return err
	}

	data := map[string]interface{}{
		"name":    customer.Name,
		"phone":   customer.Phone,
		"address": customer.Address,
	}

	return s.repository.Update(id, data)
}

func (s *Service) UpdateStatus(id uint64, isActive bool) error {
	_, err := s.GetByID(id)
	if err != nil {
		return err
	}

	return s.repository.UpdateStatus(id, isActive)
}
