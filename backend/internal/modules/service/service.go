package service

import (
	"errors"
	"strings"

	"github.com/shopspring/decimal"
	"gorm.io/gorm"
)

type ServiceService struct {
	repository *Repository
}

func NewService(repository *Repository) *ServiceService {
	return &ServiceService{repository: repository}
}

type ServiceInput struct {
	Name          string          `json:"name"`
	Description   *string         `json:"description"`
	Price         decimal.Decimal `json:"price"`
	Unit          string          `json:"unit"`
	EstimatedDays uint            `json:"estimated_days"`
}

func validateServiceInput(input *ServiceInput) error {
	input.Name = strings.TrimSpace(input.Name)
	input.Unit = strings.TrimSpace(input.Unit)

	if input.Name == "" {
		return errors.New("nama layanan wajib diisi")
	}

	if len(input.Name) > 100 {
		return errors.New("nama layanan maksimal 100 karakter")
	}

	if input.Price.LessThanOrEqual(decimal.Zero) {
		return errors.New("harga layanan harus lebih dari 0")
	}

	maxPrice := decimal.RequireFromString("9999999999.99")
	if input.Price.GreaterThan(maxPrice) {
		return errors.New("harga layanan melebihi batas maksimum")
	}

	if input.Unit != "kg" && input.Unit != "pcs" {
		return errors.New("satuan hanya boleh kg atau pcs")
	}

	if input.EstimatedDays == 0 {
		return errors.New("estimasi pengerjaan minimal 1 hari")
	}

	return nil
}

func (s *ServiceService) GetAll() ([]Service, error) {
	return s.repository.FindAll()
}

func (s *ServiceService) GetByID(id uint64) (*Service, error) {
	result, err := s.repository.FindByID(id)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, errors.New("layanan tidak ditemukan")
	}
	return result, err
}

func (s *ServiceService) Create(input *ServiceInput) (*Service, error) {
	if err := validateServiceInput(input); err != nil {
		return nil, err
	}

	result := &Service{
		Name:          input.Name,
		Description:   input.Description,
		Price:         input.Price,
		Unit:          input.Unit,
		EstimatedDays: input.EstimatedDays,
		IsActive:      true,
	}

	if err := s.repository.Create(result); err != nil {
		return nil, err
	}

	return result, nil
}

func (s *ServiceService) Update(id uint64, input *ServiceInput) (*Service, error) {
	if err := validateServiceInput(input); err != nil {
		return nil, err
	}

	existing, err := s.GetByID(id)
	if err != nil {
		return nil, err
	}

	data := map[string]interface{}{
		"name":           input.Name,
		"description":    input.Description,
		"price":          input.Price,
		"unit":           input.Unit,
		"estimated_days": input.EstimatedDays,
	}

	if err := s.repository.Update(id, data); err != nil {
		return nil, err
	}

	existing.Name = input.Name
	existing.Description = input.Description
	existing.Price = input.Price
	existing.Unit = input.Unit
	existing.EstimatedDays = input.EstimatedDays

	return existing, nil
}

func (s *ServiceService) UpdateStatus(id uint64, isActive bool) error {
	_, err := s.GetByID(id)
	if err != nil {
		return err
	}

	return s.repository.UpdateStatus(id, isActive)
}
