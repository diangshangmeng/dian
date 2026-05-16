package service

import (
	"voucher-platform/model"
	"voucher-platform/repository"
	"voucher-platform/util"
)

func CreatePaymentCodeImage(image *model.PaymentCodeImage) error {
	return repository.CreatePaymentCodeImage(image)
}

func GetPaymentCodeImageByID(id uint64) (*model.PaymentCodeImage, error) {
	image, err := repository.GetPaymentCodeImageByID(id)
	if err != nil {
		return nil, util.NewBizError(util.ErrCodePaymentCodeImageNotFound, "付款码图片不存在")
	}
	return image, nil
}

func GetPaymentCodeImageList(page int, pageSize int) ([]model.PaymentCodeImage, int64, error) {
	return repository.GetPaymentCodeImageList(page, pageSize)
}

func UpdatePaymentCodeImage(image *model.PaymentCodeImage) error {
	_, err := repository.GetPaymentCodeImageByID(uint64(image.ID))
	if err != nil {
		return util.NewBizError(util.ErrCodePaymentCodeImageNotFound, "付款码图片不存在")
	}
	return repository.UpdatePaymentCodeImage(image)
}

func DeletePaymentCodeImage(id uint64) error {
	_, err := repository.GetPaymentCodeImageByID(id)
	if err != nil {
		return util.NewBizError(util.ErrCodePaymentCodeImageNotFound, "付款码图片不存在")
	}
	return repository.DeletePaymentCodeImage(id)
}
