package service

import (
	"golang.org/x/crypto/bcrypt"
	"voucher-platform/model"
	"voucher-platform/repository"
	"voucher-platform/util"
)

func AdminLogin(username, password string) (string, error) {
	admin, err := repository.GetAdminByUsername(username)
	if err != nil {
		return "", util.NewBizError(util.ErrCodeAdminAuthFailed, "用户名或密码错误")
	}

	err = bcrypt.CompareHashAndPassword([]byte(admin.Password), []byte(password))
	if err != nil {
		return "", util.NewBizError(util.ErrCodeAdminAuthFailed, "用户名或密码错误")
	}

	return util.GenerateAdminToken(uint64(admin.ID), admin.Username)
}

func GetPendingUsers() ([]model.User, error) {
	return repository.GetPendingUsers()
}

func GetAllUsers() ([]model.User, error) {
	return repository.GetAllUsers()
}

func GetAllOrders() ([]model.Order, error) {
	return repository.GetAllOrders()
}