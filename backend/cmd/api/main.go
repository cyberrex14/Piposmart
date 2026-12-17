package main

import (
	"log"

	"pipo/backend/internal/config"
	"pipo/backend/internal/database"
	"pipo/backend/internal/routes"
)

func main() {
	// Load application configuration
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatal("Config error: ", err)
	}

	// Connect to MySQL
	db, err := database.Connect(cfg)
	if err != nil {
		log.Fatal("Database connection error: ", err)
	}

	sqlDB, err := db.DB()
	if err != nil {
		log.Fatal("Database instance error: ", err)
	}
	defer sqlDB.Close()

	log.Println("Database connected successfully")

	// Initialize Gin router
	router := routes.SetupRouter(db, cfg)

	// Start API server
	address := ":" + cfg.AppPort

	log.Println("Starting PipoSmart API on port", cfg.AppPort)

	if err := router.Run(address); err != nil {
		log.Fatal("Server error: ", err)
	}
}
