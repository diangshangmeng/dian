package service

import (
	"golang.org/x/crypto/bcrypt"
	"voucher-platform/config"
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

func GetAllOrders(page, pageSize int) ([]model.Order, int64, error) {
	var orders []model.Order
	var total int64

	query := config.DB.Model(&model.Order{})

	if err := query.Count(&total).Error; err != nil {
		return nil, 0, err
	}

	offset := (page - 1) * pageSize
	if err := query.Offset(offset).Limit(pageSize).Order("created_at DESC").Find(&orders).Error; err != nil {
		return nil, 0, err
	}

	return orders, total, nil
}

func GetUserDetail(userID uint64) (*model.User, error) {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return nil, util.NewBizError(util.ErrCodeUserNotFound, "用户不存在")
	}
	return user, nil
}

func SearchUsers(phone string, status *int, page, pageSize int) ([]model.User, int64, error) {
	return repository.GetUsersWithFilters(phone, status, page, pageSize)
}

func BanUser(userID uint64) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return util.NewBizError(util.ErrCodeUserNotFound, "用户不存在")
	}

	user.Status = 0
	return repository.UpdateUser(user)
}

func UnbanUser(userID uint64) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return util.NewBizError(util.ErrCodeUserNotFound, "用户不存在")
	}

	user.Status = 1
	return repository.UpdateUser(user)
}