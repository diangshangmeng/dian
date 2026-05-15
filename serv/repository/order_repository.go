package repository

import (
	"voucher-platform/config"
	"voucher-platform/model"
)

func CreateOrder(order *model.Order) error {
	return config.DB.Create(order).Error
}

func GetOrderByOrderNo(orderNo string) (*model.Order, error) {
	var order model.Order
	err := config.DB.Where("order_no = ?", orderNo).First(&order).Error
	if err != nil {
		return nil, err
	}
	return &order, nil
}

func GetOrderByID(id uint64) (*model.Order, error) {
	var order model.Order
	err := config.DB.Where("id = ?", id).First(&order).Error
	if err != nil {
		return nil, err
	}
	return &order, nil
}

func GetOrdersByBuyerID(buyerID uint64) ([]model.Order, error) {
	var orders []model.Order
	err := config.DB.Where("buyer_id = ?", buyerID).Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func GetOrdersBySellerID(sellerID uint64) ([]model.Order, error) {
	var orders []model.Order
	err := config.DB.Where("seller_id = ?", sellerID).Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func GetAllOrders() ([]model.Order, error) {
	var orders []model.Order
	err := config.DB.Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func UpdateOrder(order *model.Order) error {
	return config.DB.Save(order).Error
}

func UpdateOrderStatus(orderNo string, status int) error {
	return config.DB.Model(&model.Order{}).Where("order_no = ?", orderNo).Update("status", status).Error
}