package service

import (
	"time"

	"voucher-platform/repository"
	"voucher-platform/util"
)

func PlaceOrder(productID uint64, userID uint64, userPhone string) error {
	product, err := repository.GetProductByID(productID)
	if err != nil {
		return util.NewBizError(util.ErrCodeProductNotFound, "商品不存在")
	}

	if product.Status != 0 {
		return util.NewBizError(util.ErrCodeProductUnavailable, "商品不可购买")
	}

	now := time.Now()
	product.Status = 1
	product.OrderTime = &now
	product.OwnerID = uint(userID)

	if err := repository.UpdateProduct(product); err != nil {
		return err
	}

	return nil
}

func CompleteProductPayment(productID uint64) error {
	product, err := repository.GetProductByID(productID)
	if err != nil {
		return util.NewBizError(util.ErrCodeProductNotFound, "商品不存在")
	}

	if product.Status != 1 {
		return util.NewBizError(util.ErrCodeProductStatusError, "商品状态不正确")
	}

	now := time.Now()
	product.Status = 4
	product.PayTime = &now

	if err := repository.UpdateProduct(product); err != nil {
		return err
	}

	return nil
}

func ConfirmProductOrder(productID uint64) error {
	product, err := repository.GetProductByID(productID)
	if err != nil {
		return util.NewBizError(util.ErrCodeProductNotFound, "商品不存在")
	}

	if product.Status != 4 {
		return util.NewBizError(util.ErrCodeProductStatusError, "商品状态不正确")
	}

	product.Status = 0
	product.OrderTime = nil
	product.PayTime = nil

	if err := repository.UpdateProduct(product); err != nil {
		return err
	}

	return nil
}

func CancelProductOrder(productID uint64, reason string) error {
	product, err := repository.GetProductByID(productID)
	if err != nil {
		return util.NewBizError(util.ErrCodeProductNotFound, "商品不存在")
	}

	if product.Status != 4 {
		return util.NewBizError(util.ErrCodeProductStatusError, "商品状态不正确")
	}

	product.Status = 2
	product.LockReason = reason

	if err := repository.UpdateProduct(product); err != nil {
		return err
	}

	return nil
}
