package controller

import (
	"github.com/gin-gonic/gin"
	"voucher-platform/service"
	"voucher-platform/util"
)

func CreateOrder(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	var req struct {
		ListingID uint64 `json:"listing_id" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	order, seller, err := service.CreateOrder(userID, req.ListingID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"order":               order,
		"seller_payment_code": seller.PaymentCode,
	}

	util.ResponseSuccess(c, result)
}

func UploadVoucher(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	var req struct {
		OrderNo        string `json:"order_no" binding:"required"`
		PaymentVoucher string `json:"payment_voucher" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.UploadVoucher(req.OrderNo, req.PaymentVoucher, userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "上传成功")
}

func ConfirmOrder(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	var req struct {
		OrderNo string `json:"order_no" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.ConfirmOrder(req.OrderNo, userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "发券成功")
}

func GetMyBuyOrders(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	orders, err := service.GetMyBuyOrders(userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, orders)
}

func GetMySellOrders(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	orders, err := service.GetMySellOrders(userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, orders)
}

func GetOrderDetail(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)
	orderNo := c.Query("order_no")

	if orderNo == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	order, err := service.GetOrderDetail(orderNo, userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, order)
}