package repository

import (
	"voucher-platform/config"
	"voucher-platform/model"
)

func CreateUser(user *model.User) error {
	return config.DB.Create(user).Error
}

func GetUserByPhone(phone string) (*model.User, error) {
	var user model.User
	err := config.DB.Where("phone = ?", phone).First(&user).Error
	if err != nil {
		return nil, err
	}
	return &user, nil
}

func GetUserByID(id uint64) (*model.User, error) {
	var user model.User
	err := config.DB.Where("id = ?", id).First(&user).Error
	if err != nil {
		return nil, err
	}
	return &user, nil
}

func UpdateUser(user *model.User) error {
	return config.DB.Save(user).Error
}

func GetPendingUsers() ([]model.User, error) {
	var users []model.User
	err := config.DB.Where("auth_status = ?", model.AuthStatusPending).Find(&users).Error
	if err != nil {
		return nil, err
	}
	return users, nil
}

func GetAllUsers() ([]model.User, error) {
	var users []model.User
	err := config.DB.Find(&users).Error
	if err != nil {
		return nil, err
	}
	return users, nil
}