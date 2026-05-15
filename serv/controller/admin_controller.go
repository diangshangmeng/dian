package controller

import (
	"strconv"

	"github.com/gin-gonic/gin"
	"voucher-platform/service"
	"voucher-platform/util"
)

func AdminLogin(c *gin.Context) {
	var req struct {
		Username string `json:"username" binding:"required"`
		Password string `json:"password" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	token, err := service.AdminLogin(req.Username, req.Password)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"token": token,
	}

	util.ResponseSuccess(c, result)
}

func GetPendingUsers(c *gin.Context) {
	users, err := service.GetPendingUsers()
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, users)
}

func AuditUser(c *gin.Context) {
	// 定义一个更灵活的请求结构
	type AuditRequest struct {
		UserID interface{} `json:"user_id"`
		Pass   interface{} `json:"pass"`
		Remark string      `json:"remark"`
	}

	var req AuditRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(400, gin.H{
			"code":    400,
			"message": "参数绑定错误",
			"error":   err.Error(),
		})
		return
	}

	// 转换 user_id
	var userID uint64
	switch v := req.UserID.(type) {
	case float64:
		userID = uint64(v)
	case string:
		if u, err := strconv.ParseUint(v, 10, 64); err == nil {
			userID = u
		}
	case int:
		userID = uint64(v)
	case int64:
		userID = uint64(v)
	}

	// 转换 pass
	var pass bool
	switch v := req.Pass.(type) {
	case bool:
		pass = v
	case string:
		pass = v == "true"
	}

	if userID == 0 {
		c.JSON(400, gin.H{
			"code":    400,
			"message": "user_id 无效或未提供",
			"req":     req,
		})
		return
	}

	err := service.AuditUser(userID, pass, req.Remark)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "审核完成")
}

func GetAllUsers(c *gin.Context) {
	users, err := service.GetAllUsers()
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, users)
}

func SetUserStatus(c *gin.Context) {
	var req struct {
		UserID uint64 `json:"user_id" binding:"required"`
		Status int    `json:"status" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.SetUserStatus(req.UserID, req.Status)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "操作成功")
}

func ResetUserPassword(c *gin.Context) {
	var req struct {
		UserID uint64 `json:"user_id" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	newPassword, err := service.ResetUserPassword(req.UserID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"password": newPassword,
	}

	util.ResponseSuccess(c, result)
}

func GetAllOrders(c *gin.Context) {
	orders, err := service.GetAllOrders()
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, orders)
}

func AdminCancelOrder(c *gin.Context) {
	var req struct {
		OrderNo string `json:"order_no" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.CancelOrder(req.OrderNo)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "取消成功")
}

func GetCouponList(c *gin.Context) {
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

	code := c.Query("code")

	var status *int
	if s := c.Query("status"); s != "" {
		if parsed, err := strconv.Atoi(s); err == nil {
			status = &parsed
		}
	}

	result, err := service.GetCouponList(page, pageSize, code, status)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, result)
}

func GetCouponDetail(c *gin.Context) {
	idStr := c.Query("id")
	if idStr == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	id, err := strconv.ParseUint(idStr, 10, 64)
	if err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	result, err := service.GetCouponDetail(id)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, result)
}
