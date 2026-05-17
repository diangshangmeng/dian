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
	ORDER_STATUS_UNPAID    = 0
	ORDER_STATUS_PAID      = 1
	ORDER_STATUS_COMPLETED = 2
	ORDER_STATUS_CANCELLED = 3
	ORDER_STATUS_TIMEOUT   = 4
)

func UploadPaymentVoucher(orderID uint, voucherURL string) error {
	order, err := repository.GetOrderByID(orderID)
	if err != nil {
		return err
	}

	if order.Status != ORDER_STATUS_UNPAID {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确，只能为未付款状态")
	}

	order.PaymentVoucher = voucherURL
	order.Status = ORDER_STATUS_PAID

	return repository.UpdateOrder(order)
}

func ConfirmOrderByID(orderID, sellerID uint) error {
	order, err := repository.GetOrderByID(orderID)
	if err != nil {
		return err
	}

	if order.SellerID != sellerID {
		return util.NewBizError(util.ErrCodeNoPermission, "无权操作此订单")
	}

	if order.Status != ORDER_STATUS_PAID {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确，只能为已付款待确认状态")
	}

	return repository.UpdateOrderStatus(orderID, ORDER_STATUS_COMPLETED)
}

func CancelOrderByID(orderID, userID uint, isSeller bool) error {
	order, err := repository.GetOrderByID(orderID)
	if err != nil {
		return err
	}

	if isSeller {
		if order.SellerID != userID {
			return util.NewBizError(util.ErrCodeNoPermission, "无权操作此订单")
		}
		if order.Status != ORDER_STATUS_UNPAID && order.Status != ORDER_STATUS_PAID {
			return util.NewBizError(util.ErrCodeOrderStatusError, "卖家只能取消未付款或已付款待确认的订单")
		}
	} else {
		if order.BuyerID != userID {
			return util.NewBizError(util.ErrCodeNoPermission, "无权操作此订单")
		}
		if order.Status != ORDER_STATUS_UNPAID {
			return util.NewBizError(util.ErrCodeOrderStatusError, "买家只能取消未付款的订单")
		}
	}

	return repository.UpdateOrderStatus(orderID, ORDER_STATUS_CANCELLED)
}

func CloseExpiredOrders() error {
	orders, err := repository.GetExpiredOrders()
	if err != nil {
		return err
	}

	for _, order := range orders {
		tx := config.DB.Begin()

		err := repository.UpdateOrderStatus(order.ID, ORDER_STATUS_TIMEOUT)
		if err != nil {
			tx.Rollback()
			return err
		}

		product, err := repository.GetProductByID(uint64(order.ProductID))
		if err != nil {
			tx.Rollback()
			return err
		}
		product.Status = 1
		err = tx.Save(product).Error
		if err != nil {
			tx.Rollback()
			return err
		}

		tx.Commit()
	}

	return nil
}

func GetOrderDetailByID(orderID uint) (*model.Order, error) {
	order, err := repository.GetOrderByID(orderID)
	if err != nil {
		return nil, err
	}
	return order, nil
}

func GetBuyerOrders(phone string, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetOrdersByBuyerID(phone, page, pageSize)
}

func GetSellerOrders(phone string, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetOrdersBySellerPhone(phone, page, pageSize)
}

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

	product, err := repository.GetProductByID(uint64(listing.ProductID))
	if err != nil {
		tx.Rollback()
		return nil, nil, err
	}

	orderNo := util.GenerateOrderNo()
	order := &model.Order{
		OrderNo:             orderNo,
		ProductID:           product.ID,
		ProductTitle:        product.Title,
		ProductDescription:  product.Description,
		SellerID:            seller.ID,
		SellerPhone:         seller.Phone,
		ProductImageURL:     product.DisplayImageURL,
		PaymentCodeImageURL: product.PaymentImageURL,
		BuyerID:             uint(buyerID),
		BuyerPhone:          buyer.Phone,
		Status:              ORDER_STATUS_UNPAID,
		Price:               int64(listing.SellingPrice * 100),
		ExpiredAt:           time.Now().Add(15 * time.Minute),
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

	if order.Status != ORDER_STATUS_UNPAID {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确")
	}

	order.PaymentVoucher = paymentVoucher
	order.Status = ORDER_STATUS_PAID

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

	if order.Status != ORDER_STATUS_PAID {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不正确")
	}

	tx := config.DB.Begin()

	listing, err := repository.GetListingByProductID(uint64(order.ProductID))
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

	product, err := repository.GetProductByID(uint64(order.ProductID))
	if err != nil {
		tx.Rollback()
		return err
	}
	product.Status = 0
	err = tx.Save(product).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	order.Status = ORDER_STATUS_COMPLETED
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

	if order.Status != ORDER_STATUS_UNPAID && order.Status != ORDER_STATUS_PAID {
		return util.NewBizError(util.ErrCodeOrderStatusError, "订单状态不允许取消")
	}

	tx := config.DB.Begin()

	listing, err := repository.GetListingByProductID(uint64(order.ProductID))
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

	product, err := repository.GetProductByID(uint64(order.ProductID))
	if err != nil {
		tx.Rollback()
		return err
	}
	product.Status = 1
	err = tx.Save(product).Error
	if err != nil {
		tx.Rollback()
		return err
	}

	order.Status = ORDER_STATUS_CANCELLED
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

func GetMyBuyOrders(phone string, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetOrdersByBuyerID(phone, page, pageSize)
}

func GetMySellOrders(phone string, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetOrdersBySellerPhone(phone, page, pageSize)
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

func GetBuyerOrdersByPhone(phone string, status *int, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetBuyerOrdersByPhone(phone, status, page, pageSize)
}

func GetSellerOrdersByPhone(phone string, status *int, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetSellerOrdersByPhone(phone, status, page, pageSize)
}

func GetAllOrdersByPhone(phone string, status *int, page, pageSize int) ([]model.Order, int64, error) {
	return repository.GetAllOrdersByPhone(phone, status, page, pageSize)
}
