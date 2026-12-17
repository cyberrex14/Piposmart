
package transaction

import (
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/shopspring/decimal"
	"gorm.io/gorm"
)

var (
	ErrInvalidInput     = errors.New("data transaksi tidak valid")
	ErrCustomerNotFound = errors.New("pelanggan tidak ditemukan atau tidak aktif")
	ErrServiceNotFound  = errors.New("layanan tidak ditemukan atau tidak aktif")
	ErrOrderNotFound    = errors.New("pesanan tidak ditemukan")
	ErrInvalidPayment   = errors.New("data pembayaran tidak valid")
	ErrOverpayment      = errors.New("pembayaran melebihi sisa tagihan")
	ErrInvalidStatus    = errors.New("perubahan status tidak valid")
	ErrOrderCancelled   = errors.New("pesanan telah dibatalkan")
	ErrPaymentIncomplete = errors.New("pesanan belum lunas")
	ErrPaymentExists     = errors.New("pesanan sudah memiliki pembayaran dan tidak dapat dibatalkan")
)

type Service struct {
	repository *Repository
}

func NewService(repository *Repository) *Service {
	return &Service{repository: repository}
}

// Request untuk membuat pesanan.
type CreateOrderRequest struct {
	CustomerID uint64                     `json:"customer_id"`
	PickupDate *time.Time                 `json:"pickup_date"`
	Discount   decimal.Decimal            `json:"discount"`
	Notes      *string                    `json:"notes"`
	Details    []CreateOrderDetailRequest `json:"details"`
}

type CreateOrderDetailRequest struct {
	ServiceID uint64          `json:"service_id"`
	Quantity  decimal.Decimal `json:"quantity"`
}

// Membuat kode unik transaksi.
func generateCode(prefix string) (string, error) {
	randomBytes := make([]byte, 4)

	if _, err := rand.Read(randomBytes); err != nil {
		return "", err
	}

	return fmt.Sprintf(
		"%s-%s-%s",
		prefix,
		time.Now().Format("20060102"),
		strings.ToUpper(hex.EncodeToString(randomBytes)),
	), nil
}

// Membuat pesanan baru.
func (s *Service) CreateOrder(userID uint64, req CreateOrderRequest) (*Order, error) {
	if userID == 0 || req.CustomerID == 0 || len(req.Details) == 0 {
		return nil, ErrInvalidInput
	}

	if req.Discount.IsNegative() {
		return nil, ErrInvalidInput
	}

	var createdOrder Order

	err := s.repository.Transaction(func(tx *gorm.DB) error {
		_, err := s.repository.FindActiveCustomer(tx, req.CustomerID)
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return ErrCustomerNotFound
		}
		if err != nil {
			return err
		}

		orderCode, err := generateCode("ORD")
		if err != nil {
			return err
		}

		order := Order{
			OrderCode:  orderCode,
			CustomerID: req.CustomerID,
			UserID:     userID,
			OrderDate:  time.Now(),
			PickupDate: req.PickupDate,
			Discount:   req.Discount,
			Notes:      req.Notes,
			Status:     "pending",
		}

		details := make([]OrderDetail, 0, len(req.Details))
		subtotal := decimal.Zero

		for _, item := range req.Details {
			if item.ServiceID == 0 || !item.Quantity.IsPositive() {
				return ErrInvalidInput
			}

			service, err := s.repository.FindActiveService(tx, item.ServiceID)
			if errors.Is(err, gorm.ErrRecordNotFound) {
				return ErrServiceNotFound
			}
			if err != nil {
				return err
			}

			if !service.Price.IsPositive() {
				return ErrInvalidInput
			}

			detailSubtotal := item.Quantity.Mul(service.Price)

			details = append(details, OrderDetail{
				ServiceID:   service.ID,
				ServiceName: service.Name,
				Quantity:    item.Quantity,
				Unit:        service.Unit,
				UnitPrice:   service.Price,
				Subtotal:    detailSubtotal,
			})

			subtotal = subtotal.Add(detailSubtotal)
		}

		if req.Discount.GreaterThan(subtotal) {
			return ErrInvalidInput
		}

		order.Subtotal = subtotal
		order.TotalAmount = subtotal.Sub(req.Discount)

		if err := s.repository.CreateOrder(tx, &order); err != nil {
			return err
		}

		for i := range details {
			details[i].OrderID = order.ID
		}

		if err := s.repository.CreateOrderDetails(tx, details); err != nil {
			return err
		}

		history := OrderStatusHistory{
			OrderID: order.ID,
			UserID:  userID,
			Status:  "pending",
			Notes:   stringPointer("Pesanan dibuat"),
		}

		if err := s.repository.CreateStatusHistory(tx, &history); err != nil {
			return err
		}

		order.Details = details
		order.StatusHistories = []OrderStatusHistory{history}
		createdOrder = order

		return nil
	})

	if err != nil {
		return nil, err
	}

	return &createdOrder, nil
}

// Mengambil seluruh pesanan.
func (s *Service) GetAllOrders() ([]Order, error) {
	return s.repository.FindAllOrders()
}

// Mengambil detail pesanan.
func (s *Service) GetOrderByID(id uint64) (*Order, error) {
	if id == 0 {
		return nil, ErrInvalidInput
	}

	order, err := s.repository.FindOrderByID(id)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, ErrOrderNotFound
	}

	return order, err
}

// Helper pointer string.
func stringPointer(value string) *string {
	return &value
}

// Request pembayaran.
type CreatePaymentRequest struct {
	Amount        decimal.Decimal `json:"amount"`
	PaymentMethod string          `json:"payment_method"`
}

// Mencatat pembayaran DP atau pelunasan.
func (s *Service) AddPayment(orderID, userID uint64, req CreatePaymentRequest) (*Payment, error) {
	if orderID == 0 || userID == 0 || !req.Amount.IsPositive() {
		return nil, ErrInvalidPayment
	}

	switch req.PaymentMethod {
	case "cash", "transfer", "qris":
	default:
		return nil, ErrInvalidPayment
	}

	var createdPayment Payment

	err := s.repository.Transaction(func(tx *gorm.DB) error {
		order, err := s.repository.FindOrderForUpdate(tx, orderID)
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return ErrOrderNotFound
		}
		if err != nil {
			return err
		}

		if order.Status == "cancelled" {
			return ErrOrderCancelled
		}

		paid, err := s.repository.GetSuccessfulPaymentTotal(tx, orderID)
		if err != nil {
			return err
		}

		remaining := order.TotalAmount.Sub(paid)

		if !remaining.IsPositive() || req.Amount.GreaterThan(remaining) {
			return ErrOverpayment
		}

		paymentCode, err := generateCode("PAY")
		if err != nil {
			return err
		}

		now := time.Now()

		payment := Payment{
			OrderID:       orderID,
			PaymentCode:   paymentCode,
			Amount:        req.Amount,
			PaymentMethod: req.PaymentMethod,
			PaymentStatus: "success",
			PaidAt:        &now,
			ReceivedBy:    userID,
		}

		if err := s.repository.CreatePayment(tx, &payment); err != nil {
			return err
		}

		createdPayment = payment
		return nil
	})

	if err != nil {
		return nil, err
	}

	return &createdPayment, nil
}

// Mengubah status pesanan.
func (s *Service) UpdateOrderStatus(
	orderID uint64,
	userID uint64,
	newStatus string,
	notes *string,
) error {
	if orderID == 0 || userID == 0 {
		return ErrInvalidInput
	}

	err := s.repository.Transaction(func(tx *gorm.DB) error {
		order, err := s.repository.FindOrderForUpdate(tx, orderID)
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return ErrOrderNotFound
		}
		if err != nil {
			return err
		}

		allowedTransitions := map[string][]string{
			"pending":    {"processing", "cancelled"},
			"processing": {"ready", "cancelled"},
			"ready":      {"completed", "cancelled"},
		}

		allowed := false

		for _, status := range allowedTransitions[order.Status] {
			if status == newStatus {
				allowed = true
				break
			}
		}

		if !allowed {
			return ErrInvalidStatus
		}

		// Menghitung total pembayaran yang berhasil.
		paid, err := s.repository.GetSuccessfulPaymentTotal(tx, orderID)
		if err != nil {
			return err
		}

		// Pesanan harus lunas sebelum diselesaikan.
		if newStatus == "completed" && paid.LessThan(order.TotalAmount) {
			return ErrPaymentIncomplete
		}

		// Tidak boleh membatalkan pesanan yang sudah menerima pembayaran.
		if newStatus == "cancelled" && paid.GreaterThan(decimal.Zero) {
			return ErrPaymentExists
		}

		// Memperbarui status pesanan.
		if err := tx.Model(&Order{}).
			Where("id = ?", orderID).
			Update("status", newStatus).Error; err != nil {
			return err
		}

		// Menyimpan riwayat perubahan status.
		history := OrderStatusHistory{
			OrderID: orderID,
			UserID:  userID,
			Status:  newStatus,
			Notes:   notes,
		}

		return s.repository.CreateStatusHistory(tx, &history)
	})

	return err
}
