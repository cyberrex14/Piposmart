
package config

import (
	"fmt"
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	AppName string
	AppEnv  string
	AppPort string

	DBHost     string
	DBPort     string
	DBUser     string
	DBPassword string
	DBName     string

	JWTSecret      string
	JWTExpireHours int
}

func LoadConfig() (*Config, error) {
	// Load .env file.
	// Existing environment variables are not overwritten.
	if err := godotenv.Load(); err != nil {
		if !os.IsNotExist(err) {
			return nil, fmt.Errorf("failed to load .env: %w", err)
		}
	}

	expireHours, err := strconv.Atoi(
		getEnv("JWT_EXPIRE_HOURS", "24"),
	)
	if err != nil || expireHours <= 0 {
		return nil, fmt.Errorf("JWT_EXPIRE_HOURS must be a positive integer")
	}

	cfg := &Config{
		AppName:        getEnv("APP_NAME", "PipoSmart"),
		AppEnv:         getEnv("APP_ENV", "development"),
		AppPort:        getEnv("APP_PORT", "8080"),
		DBHost:         getEnv("DB_HOST", "127.0.0.1"),
		DBPort:         getEnv("DB_PORT", "3306"),
		DBUser:         getEnv("DB_USER", "root"),
		DBPassword:     getEnv("DB_PASSWORD", ""),
		DBName:         getEnv("DB_NAME", "pipo_db"),
		JWTSecret:      os.Getenv("JWT_SECRET"),
		JWTExpireHours: expireHours,
	}

	if cfg.JWTSecret == "" {
		return nil, fmt.Errorf("JWT_SECRET is required")
	}

	if cfg.AppPort == "" || cfg.DBHost == "" ||
		cfg.DBPort == "" || cfg.DBName == "" {
		return nil, fmt.Errorf("application or database configuration is incomplete")
	}

	return cfg, nil
}

func getEnv(key, fallback string) string {
	value := os.Getenv(key)
	if value == "" {
		return fallback
	}
	return value
}
