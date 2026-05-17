package controller

import (
	"strconv"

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

	page := 1
	pageSize := 20

	if p := c.Query("page"); p != "" {
		if parsed, err := strconv.Atoi(p); err == nil && parsed > 0 {
			page = parsed
		}
	}
	if ps := c.Query("page_size"); ps != "" {
		if parsed, err := strconv.Atoi(ps); err == nil && parsed > 0 && parsed <= 100 {
			pageSize = parsed
		}
	}

	orders, total, err := service.GetMyBuyOrders(userID, page, pageSize)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"orders":    orders,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	}

	util.ResponseSuccess(c, result)
}

func GetMySellOrders(c *gin.Context) {
	userID := c.MustGet("userID").(uint64)

	page := 1
	pageSize := 20

	if p := c.Query("page"); p != "" {
		if parsed, err := strconv.Atoi(p); err == nil && parsed > 0 {
			page = parsed
		}
	}
	if ps := c.Query("page_size"); ps != "" {
		if parsed, err := strconv.Atoi(ps); err == nil && parsed > 0 && parsed <= 100 {
			pageSize = parsed
		}
	}

	orders, total, err := service.GetMySellOrders(userID, page, pageSize)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"orders":    orders,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	}

	util.ResponseSuccess(c, result)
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