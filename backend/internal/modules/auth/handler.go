package auth

import (
	"errors"
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"
)

type Handler struct {
	service *Service
}

func NewHandler(service *Service) *Handler {
	return &Handler{service: service}
}

type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

func (h *Handler) Login(c *gin.Context) {
	var request LoginRequest

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"success": false,
			"message": "Email dan password wajib diisi dengan format yang benar",
		})
		return
	}

	result, err := h.service.Login(
		strings.TrimSpace(request.Email),
		request.Password,
	)

	if err != nil {
		switch {
		case errors.Is(err, ErrInvalidCredentials):
			c.JSON(http.StatusUnauthorized, gin.H{
				"success": false,
				"message": "Email atau password salah",
			})

		case errors.Is(err, ErrInactiveAccount):
			c.JSON(http.StatusForbidden, gin.H{
				"success": false,
				"message": "Akun tidak aktif",
			})

		default:
			c.JSON(http.StatusInternalServerError, gin.H{
				"success": false,
				"message": "Terjadi kesalahan pada server",
			})
		}
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Login berhasil",
		"data":    result,
	})
}

func (h *Handler) Me(c *gin.Context) {
	userID, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"success": false,
			"message": "Autentikasi diperlukan",
		})
		return
	}

	role, _ := c.Get("user_role")

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"message": "Identitas pengguna berhasil diverifikasi",
		"data": gin.H{
			"user_id": userID,
			"role":    role,
		},
	})
}
