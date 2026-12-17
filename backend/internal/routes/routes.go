package routes

import (
	"net/http"

	"pipo/backend/internal/config"
	"pipo/backend/internal/middleware"
	"pipo/backend/internal/modules/auth"
	"pipo/backend/internal/modules/customer"
	"pipo/backend/internal/modules/dashboard"
	servicemodule "pipo/backend/internal/modules/service"
	transactionmodule "pipo/backend/internal/modules/transaction"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func SetupRouter(db *gorm.DB, cfg *config.Config) *gin.Engine {
	router := gin.Default()

	authRepository := auth.NewRepository(db)
	authService := auth.NewService(
		authRepository,
		cfg.JWTSecret,
		cfg.JWTExpireHours,
	)
	authHandler := auth.NewHandler(authService)

	customerRepository := customer.NewRepository(db)
	customerService := customer.NewService(customerRepository)
	customerHandler := customer.NewHandler(customerService)

	serviceRepository := servicemodule.NewRepository(db)
	serviceService := servicemodule.NewService(serviceRepository)
	serviceHandler := servicemodule.NewHandler(serviceService)

	dashboardRepository := dashboard.NewRepository(db)
	dashboardService := dashboard.NewService(dashboardRepository)
	dashboardHandler := dashboard.NewHandler(dashboardService)

	// Transaction
	transactionRepository := transactionmodule.NewRepository(db)
	transactionService := transactionmodule.NewService(transactionRepository)
	transactionHandler := transactionmodule.NewHandler(transactionService)

	api := router.Group("/api/v1")
	{
		// Public endpoints
		api.GET("/health", func(c *gin.Context) {
			c.JSON(http.StatusOK, gin.H{
				"success": true,
				"message": "Pipo API is running",
			})
		})

		api.POST("/auth/login", authHandler.Login)

		// Protected endpoints
		protected := api.Group("")
		protected.Use(middleware.AuthMiddleware(cfg.JWTSecret))

		protected.GET("/auth/me", authHandler.Me)

		// Customers
		protected.GET("/customers", customerHandler.GetAll)
		protected.GET("/customers/:id", customerHandler.GetByID)
		protected.POST("/customers", customerHandler.Create)
		protected.PUT("/customers/:id", customerHandler.Update)
		protected.PATCH("/customers/:id/status", customerHandler.UpdateStatus)

		// Services
		protected.GET("/services", serviceHandler.GetAll)
		protected.GET("/services/:id", serviceHandler.GetByID)
		protected.POST("/services", serviceHandler.Create)
		protected.PUT("/services/:id", serviceHandler.Update)
		protected.PATCH("/services/:id/status", serviceHandler.UpdateStatus)

		// Dashboard
		protected.GET("/dashboard/summary", dashboardHandler.GetSummary)

		// Transactions / Orders
		protected.GET("/orders", transactionHandler.GetAll)
		protected.GET("/orders/:id", transactionHandler.GetByID)
		protected.POST("/orders", transactionHandler.Create)
		protected.PATCH("/orders/:id/status", transactionHandler.UpdateStatus)

		// Payments
		protected.POST("/orders/:id/payments", transactionHandler.AddPayment)
		protected.GET("/orders/:id/payments", transactionHandler.GetPayments)
	}

	return router
}
