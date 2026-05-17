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

	orders, total, err := service.GetAllOrders(page, pageSize)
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

func GetUserDetail(c *gin.Context) {
	userIDStr := c.Query("user_id")
	if userIDStr == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	userID, err := strconv.ParseUint(userIDStr, 10, 64)
	if err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	user, err := service.GetUserDetail(userID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, user)
}

func SearchUsers(c *gin.Context) {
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

	phone := c.Query("phone")

	var status *int
	if s := c.Query("status"); s != "" {
		if parsed, err := strconv.Atoi(s); err == nil {
			status = &parsed
		}
	}

	users, total, err := service.SearchUsers(phone, status, page, pageSize)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"users":     users,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	}

	util.ResponseSuccess(c, result)
}

func BanUser(c *gin.Context) {
	var req struct {
		UserID uint64 `json:"user_id" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.BanUser(req.UserID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "封禁成功")
}

func UnbanUser(c *gin.Context) {
	var req struct {
		UserID uint64 `json:"user_id" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	err := service.UnbanUser(req.UserID)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseMessage(c, "解封成功")
}
