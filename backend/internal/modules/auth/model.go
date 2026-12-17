package auth

import "time"

type Role struct {
	ID          uint64    `gorm:"primaryKey;autoIncrement"`
	Name        string    `gorm:"type:varchar(50);uniqueIndex;not null"`
	Description *string   `gorm:"type:varchar(255)"`
	CreatedAt   time.Time `gorm:"autoCreateTime"`
}

func (Role) TableName() string {
	return "roles"
}

type User struct {
	ID        uint64  `gorm:"primaryKey;autoIncrement"`
	RoleID    uint64  `gorm:"not null;index"`
	Name      string  `gorm:"type:varchar(100);not null"`
	Email     string  `gorm:"type:varchar(150);uniqueIndex;not null"`
	Password  string  `gorm:"type:varchar(255);not null"`
	Phone     *string `gorm:"type:varchar(20)"`
	IsActive  bool    `gorm:"not null;default:true"`
	CreatedAt time.Time
	UpdatedAt time.Time
	Role      Role `gorm:"foreignKey:RoleID"`
}

func (User) TableName() string {
	return "users"
}
