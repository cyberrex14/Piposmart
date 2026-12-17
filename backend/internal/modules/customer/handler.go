package customer

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

type Handler struct {
	service *Service
}

func NewHandler(service *Service) *Handler {
	return &Handler{service: service}
}

type CustomerRequest struct {
	Name    string  `json:"name" binding:"required"`
	Phone   string  `json:"phone" binding:"required"`
	Address *string `json:"address"`
}

type StatusRequest struct {
	IsActive *bool `json:"is_active" binding:"required"`
}

func (h *Handler) GetAll(c *gin.Context) {
	customers, err := h.service.GetAll()
	if err != nil {
		internalError(c)
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Daftar pelanggan berhasil diambil",
		"data":    customers,
	})
}

func (h *Handler) GetByID(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil || id == 0 {
		badRequest(c, "ID pelanggan tidak valid")
		return
	}

	customer, err := h.service.GetByID(id)
	if errors.Is(err, ErrCustomerNotFound) {
		notFound(c)
		return
	}
	if err != nil {
		internalError(c)
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Detail pelanggan berhasil diambil",
		"data":    customer,
	})
}

func (h *Handler) Create(c *gin.Context) {
	var request CustomerRequest

	if err := c.ShouldBindJSON(&request); err != nil {
		badRequest(c, "Nama dan nomor telepon wajib diisi")
		return
	}

	customer := Customer{
		Name:     request.Name,
		Phone:    request.Phone,
		Address:  request.Address,
		IsActive: true,
	}

	if err := h.service.Create(&customer); err != nil {
		if errors.Is(err, ErrInvalidCustomer) {
			badRequest(c, "Data pelanggan tidak valid")
			return
		}
		internalError(c)
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"success": true,
		"message": "Pelanggan berhasil ditambahkan",
		"data":    customer,
	})
}

func (h *Handler) Update(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil || id == 0 {
		badRequest(c, "ID pelanggan tidak valid")
		return
	}

	var request CustomerRequest
	if err := c.ShouldBindJSON(&request); err != nil {
		badRequest(c, "Nama dan nomor telepon wajib diisi")
		return
	}

	customer := Customer{
		Name:    request.Name,
		Phone:   request.Phone,
		Address: request.Address,
	}

	if err := h.service.Update(id, &customer); err != nil {
		if errors.Is(err, ErrCustomerNotFound) {
			notFound(c)
			return
		}
		if errors.Is(err, ErrInvalidCustomer) {
			badRequest(c, "Data pelanggan tidak valid")
			return
		}
		internalError(c)
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Data pelanggan berhasil diperbarui",
	})
}

func (h *Handler) UpdateStatus(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil || id == 0 {
		badRequest(c, "ID pelanggan tidak valid")
		return
	}

	var request StatusRequest
	if err := c.ShouldBindJSON(&request); err != nil {
		badRequest(c, "Status aktif wajib diisi")
		return
	}

	if err := h.service.UpdateStatus(id, *request.IsActive); err != nil {
		if errors.Is(err, ErrCustomerNotFound) {
			notFound(c)
			return
		}
		internalError(c)
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Status pelanggan berhasil diperbarui",
	})
}

func badRequest(c *gin.Context, message string) {
	c.JSON(http.StatusBadRequest, gin.H{
		"success": false,
		"message": message,
	})
}

func notFound(c *gin.Context) {
	c.JSON(http.StatusNotFound, gin.H{
		"success": false,
		"message": "Pelanggan tidak ditemukan",
	})
}

func internalError(c *gin.Context) {
	c.JSON(http.StatusInternalServerError, gin.H{
		"success": false,
		"message": "Terjadi kesalahan pada server",
	})
}
