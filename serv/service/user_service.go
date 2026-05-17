package service

import (
	"voucher-platform/model"
	"voucher-platform/repository"
	"voucher-platform/util"

	"golang.org/x/crypto/bcrypt"
)

func SubmitAuth(userID uint64, cityID uint, idCardFront, idCardBack, businessLicense, paymentCode string) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return err
	}

	user.CityID = cityID
	user.IDCardFront = idCardFront
	user.IDCardBack = idCardBack
	user.BusinessLicense = businessLicense
	user.PaymentCode = paymentCode
	user.AuthStatus = model.AuthStatusPending

	return repository.UpdateUser(user)
}

func GetAuthStatus(userID uint64) (*model.User, error) {
	return repository.GetUserByID(userID)
}

func AuditUser(userID uint64, pass bool, remark string) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return err
	}

	if pass {
		user.AuthStatus = model.AuthStatusApproved
		user.AuditRemark = ""
	} else {
		user.AuthStatus = model.AuthStatusRejected
		user.AuditRemark = remark
	}

	return repository.UpdateUser(user)
}

func SetUserStatus(userID uint64, status int) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return err
	}

	user.Status = status
	return repository.UpdateUser(user)
}

func ResetUserPassword(userID uint64) (string, error) {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return "", err
	}

	newPassword := user.Phone
	hashedPassword, _ := bcrypt.GenerateFromPassword([]byte(newPassword), bcrypt.DefaultCost)
	user.Password = string(hashedPassword)

	err = repository.UpdateUser(user)
	if err != nil {
		return "", err
	}

	return newPassword, nil
}

func GetUserByID(userID uint64) (*model.User, error) {
	return repository.GetUserByID(userID)
}

func CheckUserAuthStatus(userID uint64) error {
	user, err := repository.GetUserByID(userID)
	if err != nil {
		return err
	}

	if user.AuthStatus != 2 {
		return util.NewBizError(util.ErrCodeUserNotAuth, "用户未通过认证")
	}

	if user.Status != 1 {
		return util.NewBizError(util.ErrCodeUserDisabled, "用户已被禁用")
	}

	return nil
}

func GetUserByPhone(phone string) (*model.User, error) {
	return repository.GetUserByPhone(phone)
}
