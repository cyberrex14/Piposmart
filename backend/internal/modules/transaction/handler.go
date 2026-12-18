package transaction

import (
	"errors"
	"log"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type Handler struct {
	service *Service
}

func NewHandler(service *Service) *Handler {
	return &Handler{service: service}
}

func response(c *gin.Context, status int, success bool, message string, data interface{}) {
	c.JSON(status, gin.H{
		"success": success,
		"message": message,
		"data":    data,
	})
}

// Mengambil user ID dari JWT middleware.
func getAuthenticatedUserID(c *gin.Context) (uint64, bool) {
	value, exists := c.Get("user_id")
	if !exists {
		return 0, false
	}

	userID, ok := value.(uint64)
	return userID, ok && userID > 0
}

// Mengambil ID dari URL.
func getOrderID(c *gin.Context) (uint64, error) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil || id == 0 {
		return 0, ErrInvalidInput
	}

	return id, nil
}

// POST /orders
func (h *Handler) Create(c *gin.Context) {
	userID, ok := getAuthenticatedUserID(c)
	if !ok {
		response(
			c,
			http.StatusUnauthorized,
			false,
			"User tidak terautentikasi",
			nil,
		)
		return
	}

	var req CreateOrderRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		log.Printf(
			"[CREATE ORDER] JSON binding error: %v",
			err,
		)

		response(
			c,
			http.StatusBadRequest,
			false,
			"Format data pesanan tidak valid",
			nil,
		)
		return
	}

	log.Printf(
		"[CREATE ORDER] Request parsed successfully. CustomerID=%d, Details=%d",
		req.CustomerID,
		len(req.Details),
	)

	order, err := h.service.CreateOrder(userID, req)
	if err != nil {
		log.Printf(
			"[CREATE ORDER] Service error: %v",
			err,
		)

		handleTransactionError(c, err)
		return
	}

	response(
		c,
		http.StatusCreated,
		true,
		"Pesanan berhasil dibuat",
		order,
	)
}

// GET /orders
func (h *Handler) GetAll(c *gin.Context) {
	orders, err := h.service.GetAllOrders()
	if err != nil {
		response(
			c,
			http.StatusInternalServerError,
			false,
			"Gagal mengambil daftar pesanan",
			nil,
		)
		return
	}

	response(
		c,
		http.StatusOK,
		true,
		"Daftar pesanan berhasil diambil",
		orders,
	)
}

// GET /orders/:id
func (h *Handler) GetByID(c *gin.Context) {
	id, err := getOrderID(c)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	order, err := h.service.GetOrderByID(id)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	response(
		c,
		http.StatusOK,
		true,
		"Detail pesanan berhasil diambil",
		order,
	)
}

// PATCH /orders/:id/status
func (h *Handler) UpdateStatus(c *gin.Context) {
	userID, ok := getAuthenticatedUserID(c)
	if !ok {
		response(
			c,
			http.StatusUnauthorized,
			false,
			"User tidak terautentikasi",
			nil,
		)
		return
	}

	id, err := getOrderID(c)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	var req struct {
		Status string  `json:"status"`
		Notes  *string `json:"notes"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		log.Printf(
			"[UPDATE ORDER STATUS] JSON binding error: %v",
			err,
		)

		response(
			c,
			http.StatusBadRequest,
			false,
			"Format status tidak valid",
			nil,
		)
		return
	}

	err = h.service.UpdateOrderStatus(
		id,
		userID,
		req.Status,
		req.Notes,
	)

	if err != nil {
		handleTransactionError(c, err)
		return
	}

	response(
		c,
		http.StatusOK,
		true,
		"Status pesanan berhasil diperbarui",
		nil,
	)
}

// POST /orders/:id/payments
func (h *Handler) AddPayment(c *gin.Context) {
	userID, ok := getAuthenticatedUserID(c)
	if !ok {
		response(
			c,
			http.StatusUnauthorized,
			false,
			"User tidak terautentikasi",
			nil,
		)
		return
	}

	id, err := getOrderID(c)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	var req CreatePaymentRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		log.Printf(
			"[ADD PAYMENT] JSON binding error: %v",
			err,
		)

		response(
			c,
			http.StatusBadRequest,
			false,
			"Format pembayaran tidak valid",
			nil,
		)
		return
	}

	payment, err := h.service.AddPayment(
		id,
		userID,
		req,
	)

	if err != nil {
		handleTransactionError(c, err)
		return
	}

	response(
		c,
		http.StatusCreated,
		true,
		"Pembayaran berhasil dicatat",
		payment,
	)
}

// GET /orders/:id/payments
func (h *Handler) GetPayments(c *gin.Context) {
	id, err := getOrderID(c)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	order, err := h.service.GetOrderByID(id)
	if err != nil {
		handleTransactionError(c, err)
		return
	}

	response(
		c,
		http.StatusOK,
		true,
		"Riwayat pembayaran berhasil diambil",
		order.Payments,
	)
}

// Penanganan error transaksi.
func handleTransactionError(c *gin.Context, err error) {
	switch {
	case errors.Is(err, ErrInvalidInput),
		errors.Is(err, ErrInvalidPayment),
		errors.Is(err, ErrInvalidStatus):

		response(
			c,
			http.StatusBadRequest,
			false,
			err.Error(),
			nil,
		)

	case errors.Is(err, ErrCustomerNotFound),
		errors.Is(err, ErrServiceNotFound),
		errors.Is(err, ErrOrderNotFound),
		errors.Is(err, gorm.ErrRecordNotFound):

		response(
			c,
			http.StatusNotFound,
			false,
			err.Error(),
			nil,
		)

	case errors.Is(err, ErrOverpayment),
		errors.Is(err, ErrOrderCancelled),
		errors.Is(err, ErrPaymentIncomplete),
		errors.Is(err, ErrPaymentExists):

		response(
			c,
			http.StatusConflict,
			false,
			err.Error(),
			nil,
		)

	default:
		log.Printf(
			"[TRANSACTION ERROR] Unexpected error: %v",
			err,
		)

		response(
			c,
			http.StatusInternalServerError,
			false,
			"Terjadi kesalahan pada server",
			nil,
		)
	}
}
