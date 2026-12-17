
package main

import (
	"errors"
	"fmt"
	"log"
	"os"

	"pipo/backend/internal/config"
	"pipo/backend/internal/database"
	"pipo/backend/internal/modules/auth"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

func main() {
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatal("Config error: ", err)
	}

	db, err := database.Connect(cfg)
	if err != nil {
		log.Fatal("Database connection error: ", err)
	}

	sqlDB, err := db.DB()
	if err != nil {
		log.Fatal("Database instance error: ", err)
	}
	defer sqlDB.Close()

	adminName := os.Getenv("ADMIN_NAME")
	adminEmail := os.Getenv("ADMIN_EMAIL")
	adminPassword := os.Getenv("ADMIN_PASSWORD")

	if adminName == "" || adminEmail == "" || adminPassword == "" {
		log.Fatal("ADMIN_NAME, ADMIN_EMAIL, and ADMIN_PASSWORD are required")
	}

	if len(adminPassword) < 12 {
		log.Fatal("ADMIN_PASSWORD must contain at least 12 characters")
	}

	// Find or create admin role.
	var role auth.Role
	err = db.Where("name = ?", "admin").
		First(&role).Error

	if errors.Is(err, gorm.ErrRecordNotFound) {
		description := "Administrator system"
		role = auth.Role{
			Name:        "admin",
			Description: &description,
		}

		if err := db.Create(&role).Error; err != nil {
			log.Fatal("Failed to create admin role: ", err)
		}
	} else if err != nil {
		log.Fatal("Failed to retrieve admin role: ", err)
	}

	// Check whether admin account already exists.
	var existingUser auth.User
	err = db.Where("email = ?", adminEmail).
		First(&existingUser).Error

	if err == nil {
		log.Println("Admin account already exists. No changes made.")
		return
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		log.Fatal("Failed to check admin account: ", err)
	}

	// Hash password before storing it.
	hashedPassword, err := bcrypt.GenerateFromPassword(
		[]byte(adminPassword),
		bcrypt.DefaultCost,
	)
	if err != nil {
		log.Fatal("Password hashing failed: ", err)
	}

	user := auth.User{
		RoleID:   role.ID,
		Name:     adminName,
		Email:    adminEmail,
		Password: string(hashedPassword),
		IsActive: true,
	}

	if err := db.Create(&user).Error; err != nil {
		log.Fatal("Failed to create admin account: ", err)
	}

	fmt.Println("Admin account created successfully.")
	fmt.Println("Role:", role.Name)
	fmt.Println("Email:", user.Email)
}
