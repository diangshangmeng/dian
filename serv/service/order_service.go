package service

import (
	"context"
	"fmt"
	"time"

	"voucher-platform/config"
	"voucher-platform/model"
	"voucher-platform/repository"
	"voucher-platform/util"
)

const (
	OrderStatusPending   = 0
	OrderStatusAuditing  = 1
	OrderStatusCompleted = 2
	OrderStatusCancelled = 3
)

func CreateOrder(buyerID uint64, listingID uint64) (*model.Order, *model.User, error) {
	err := CheckUserAuthStatus(buyerID)
	if err != nil {
		return nil, nil, err
	}

	listing, err := repository.GetListingByID(listingID)
	if err != nil {
		return nil, nil, err
	}

	if listing.Status != 0 {
		return nil, nil, util.NewBizError(util.ErrCodeListingStatusError, "挂单已被购买")
	}

	coupon, err := repository.GetCouponByID(uint64(listing.CouponID))
	if err != nil {
		return nil, nil, err
	}

	seller, err := repository.GetUserByID(uint64(coupon.UserID))
	if err != nil {
		return nil, nil, err
	}

	buyer, err := repository.GetUserByID(buyerID)
	if err != nil {
		return nil, nil, err
	}

	if buyer.CityID != seller.CityID {
		return nil, nil, util.NewBizError(util.ErrCodeNotSameCity, "只能购买同城市的券码")
	}

	if buyer.ID == seller.ID {
		return nil, nil, util.NewBizError(util.ErrCodeCannotBuyOwn, "不能购买自己的券码")
	}

	tx := config.DB.Begin()

	listing.Status = 1
	err = tx.Save(listing).Error
	if err != nil {
		tx.Rollback()
		return nil, nil, err
	}

	coupon.Status = 2
	err = tx.Save(coupon).Error
	if err != nil {
		tx.Rollback()
		return nil, nil, err
	}

	orderNo := util.GenerateOrderNo()
	order := &model.Order{
		OrderNo:   orderNo,
		ListingID: uint(listing.ID),
		BuyerID:   uint(buyerID),
		SellerID:  uint(coupon.UserID),
		Status:    OrderStatusPending,
	}

	err = tx.Create(order).Error
	if err != nil {
		tx.Rollback()
		return nil, nil, err
	}

	tx.Commit()

	ctx := context.Background()
	redisKey := fmt.Sprintf("order_lock:%s", orderNo)
	config.RedisClient.Set(ctx, redisKey, "locked", 15*time.Minute)

	return order, seller, nil
}

func UploadVoucher(orderNo string, paymentVoucher string, buyerID uint64) error {
	order, err := repository.GetOrderByOrderNo(orderNo)
	if err != nil {
		return err
	}

	if uint64(order.BuyerID) != buyerID {
		return util.NewBizError(util.ErrCodeNoPermission, "无权操作此订单")
	}

	if order.Status != OrderStatusPending {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确")
	}

	order.PaymentVoucher = paymentVoucher
	order.Status = OrderStatusAuditing

	return repository.UpdateOrder(order)
}

func ConfirmOrder(orderNo string, sellerID uint64) error {
	order, err := repository.GetOrderByOrderNo(orderNo)
	if err != nil {
		return err
	}

	if uint64(order.SellerID) != sellerID {
		return util.NewBizError(util.ErrCodeNoPermission, "无权操作此订单")
	}

	if order.Status != OrderStatusAuditing {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确")
	}

	tx := config.DB.Begin()

	listing, err := repository.GetListingByID(uint64(order.ListingID))
	if err != nil {
		tx.Rollback()
		return err
	}

	coupon, err := repository.GetCouponByID(uint64(listing.CouponID))
	if err != nil {
		tx.Rollback()
		return err
	}

	coupon.UserID = uint(order.BuyerID)
	coupon.Status = 0
	err = tx.Save(coupon).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	listing.Status = 1
	err = tx.Save(listing).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	order.Status = OrderStatusCompleted
	err = tx.Save(order).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	ctx := context.Background()
	redisKey := fmt.Sprintf("order_lock:%s", orderNo)
	config.RedisClient.Del(ctx, redisKey)

	tx.Commit()
	return nil
}

func CancelOrder(orderNo string) error {
	order, err := repository.GetOrderByOrderNo(orderNo)
	if err != nil {
		return err
	}

	if order.Status != OrderStatusPending && order.Status != OrderStatusAuditing {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不允许取消")
	}

	tx := config.DB.Begin()

	listing, err := repository.GetListingByID(uint64(order.ListingID))
	if err != nil {
		tx.Rollback()
		return err
	}

	coupon, err := repository.GetCouponByID(uint64(listing.CouponID))
	if err != nil {
		tx.Rollback()
		return err
	}

	coupon.Status = 0
	err = tx.Save(coupon).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	listing.Status = 0
	err = tx.Save(listing).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	order.Status = OrderStatusCancelled
	err = tx.Save(order).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	ctx := context.Background()
	redisKey := fmt.Sprintf("order_lock:%s", orderNo)
	config.RedisClient.Del(ctx, redisKey)

	tx.Commit()
	return nil
}

func GetMyBuyOrders(userID uint64) ([]model.Order, error) {
	err := CheckUserAuthStatus(userID)
	if err != nil {
		return nil, err
	}

	return repository.GetOrdersByBuyerID(userID)
}

func GetMySellOrders(userID uint64) ([]model.Order, error) {
	err := CheckUserAuthStatus(userID)
	if err != nil {
		return nil, err
	}

	return repository.GetOrdersBySellerID(userID)
}

func GetOrderDetail(orderNo string, userID uint64) (*model.Order, error) {
	order, err := repository.GetOrderByOrderNo(orderNo)
	if err != nil {
		return nil, err
	}

	if uint64(order.BuyerID) != userID && uint64(order.SellerID) != userID {
		return nil, util.NewBizError(util.ErrCodeNoPermission, "无权查看此订单")
	}

	return order, nil
}