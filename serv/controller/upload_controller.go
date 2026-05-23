package controller

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"go.uber.org/zap"
	"voucher-platform/config"
	"voucher-platform/repository"
	"voucher-platform/util"
)

type UploadRequest struct {
	ImageType string `form:"image_type"`
	UserID   uint64 `form:"user_id"`
	OrderNo  string `form:"order_no"`
}

var validImageTypes = map[string]bool{
	"id_card_front":     true,
	"id_card_back":      true,
	"business_license":  true,
	"payment_code":      true,
	"payment_voucher":   true,
}

var imageTypeDirectories = map[string]string{
	"id_card_front":     "auth",
	"id_card_back":      "auth",
	"business_license":  "auth",
	"payment_code":      "auth",
	"payment_voucher":   "order",
}

func UploadImage(c *gin.Context) {
	file, err := c.FormFile("file")
	if err != nil {
		util.ResponseError(c, 400, "请选择图片")
		return
	}

	if file.Size > config.AppConfig.MaxImageSize {
		util.ResponseError(c, 400, "图片大小不能超过2MB")
		return
	}

	ext := strings.ToLower(filepath.Ext(file.Filename))
	if ext != ".jpg" && ext != ".jpeg" && ext != ".png" {
		util.ResponseError(c, 400, "仅支持jpg/jpeg/png格式")
		return
	}

	var req UploadRequest
	if err := c.ShouldBind(&req); err != nil {
		util.ResponseError(c, 400, "缺少必要参数：image_type")
		return
	}

	if !validImageTypes[req.ImageType] {
		util.ResponseError(c, 400, "不支持的图片类型")
		return
	}

	var userID uint64
	if req.UserID > 0 {
		userID = req.UserID
	} else {
		userID = c.MustGet("userID").(uint64)
	}

	user, err := repository.GetUserByID(userID)
	if err != nil {
		util.ResponseError(c, 400, "用户不存在")
		return
	}
	userPhone := user.Phone

	dirType := imageTypeDirectories[req.ImageType]
	var fileName string

	if dirType == "auth" {
		if userID == 0 {
			util.ResponseError(c, 400, "缺少用户ID")
			return
		}
		fileName = fmt.Sprintf("%s%s", req.ImageType, ext)
	} else {
		if req.OrderNo == "" {
			util.ResponseError(c, 400, "缺少订单号")
			return
		}
		timestamp := time.Now().Format("20060102150405")
		fileName = fmt.Sprintf("%s_%s%s", req.OrderNo, timestamp, ext)
	}

	uploadPath := filepath.Join(config.AppConfig.ImageUploadPath, userPhone, dirType)

	err = os.MkdirAll(uploadPath, os.ModePerm)
	if err != nil {
		util.ResponseError(c, 500, "创建目录失败")
		return
	}

	filePath := filepath.Join(uploadPath, fileName)

	err = c.SaveUploadedFile(file, filePath)
	if err != nil {
		util.ResponseError(c, 500, "上传失败")
		return
	}

	url := fmt.Sprintf("/uploads/%s/%s/%s", userPhone, dirType, fileName)
	fullUrl := util.GetFullImageURL(url)
	result := gin.H{
		"url": fullUrl,
		"type": req.ImageType,
	}

	util.ResponseSuccess(c, result)
}

func UploadAuthImage(c *gin.Context) {
	file, err := c.FormFile("file")
	if err != nil {
		util.ResponseError(c, 400, "请选择图片")
		return
	}

	if file.Size > config.AppConfig.MaxImageSize {
		util.ResponseError(c, 400, "图片大小不能超过2MB")
		return
	}

	ext := strings.ToLower(filepath.Ext(file.Filename))
	if ext != ".jpg" && ext != ".jpeg" && ext != ".png" {
		util.ResponseError(c, 400, "仅支持jpg/jpeg/png格式")
		return
	}

	var req UploadRequest
	if err := c.ShouldBind(&req); err != nil {
		util.ResponseError(c, 400, "缺少必要参数：image_type")
		return
	}

	if !validImageTypes[req.ImageType] {
		util.ResponseError(c, 400, "不支持的图片类型")
		return
	}

	if imageTypeDirectories[req.ImageType] != "auth" {
		util.ResponseError(c, 400, "此接口只支持上传审核资料图片")
		return
	}

	userID := c.MustGet("userID").(uint64)
	if userID == 0 {
		util.ResponseError(c, 400, "缺少用户ID")
		return
	}

	user, err := repository.GetUserByID(userID)
	if err != nil {
		util.ResponseError(c, 400, "用户不存在")
		return
	}
	userPhone := user.Phone

	fileName := fmt.Sprintf("%s%s", req.ImageType, ext)

	uploadPath := filepath.Join(config.AppConfig.ImageUploadPath, userPhone, "auth")

	err = os.MkdirAll(uploadPath, os.ModePerm)
	if err != nil {
		util.ResponseError(c, 500, "创建目录失败")
		return
	}

	filePath := filepath.Join(uploadPath, fileName)

	err = c.SaveUploadedFile(file, filePath)
	if err != nil {
		util.ResponseError(c, 500, "上传失败")
		return
	}

	url := fmt.Sprintf("/uploads/%s/auth/%s", userPhone, fileName)
	fullUrl := util.GetFullImageURL(url)
	result := gin.H{
		"url": fullUrl,
		"type": req.ImageType,
	}

	util.ResponseSuccess(c, result)
}

func UploadOrderImage(c *gin.Context) {
	util.GetLogger().Info("UploadOrderImage - 开始处理请求")
	
	file, err := c.FormFile("file")
	if err != nil {
		util.GetLogger().Error("UploadOrderImage - 获取文件失败", zap.Error(err))
		util.ResponseError(c, 400, "请选择图片")
		return
	}
	util.GetLogger().Info("UploadOrderImage - 获取文件成功",
		util.StringField("file_name", file.Filename),
		util.Int64Field("file_size", file.Size))

	if file.Size > config.AppConfig.MaxImageSize {
		util.GetLogger().Error("UploadOrderImage - 文件过大",
			util.Int64Field("file_size", file.Size),
			util.Int64Field("max_size", config.AppConfig.MaxImageSize))
		util.ResponseError(c, 400, "图片大小不能超过2MB")
		return
	}

	ext := strings.ToLower(filepath.Ext(file.Filename))
	util.GetLogger().Info("UploadOrderImage - 文件扩展名", util.StringField("ext", ext))
	if ext != ".jpg" && ext != ".jpeg" && ext != ".png" {
		util.GetLogger().Error("UploadOrderImage - 不支持的格式", util.StringField("ext", ext))
		util.ResponseError(c, 400, "仅支持jpg/jpeg/png格式")
		return
	}

	var req UploadRequest
	if err := c.ShouldBind(&req); err != nil {
		util.GetLogger().Error("UploadOrderImage - 绑定参数失败", zap.Error(err))
		util.ResponseError(c, 400, "缺少必要参数")
		return
	}
	util.GetLogger().Info("UploadOrderImage - 参数绑定成功",
		util.StringField("image_type", req.ImageType),
		util.StringField("order_no", req.OrderNo),
		util.Uint64Field("user_id", req.UserID))

	if req.ImageType == "" || req.ImageType != "payment_voucher" {
		req.ImageType = "payment_voucher"
	}

	if req.OrderNo == "" {
		util.GetLogger().Error("UploadOrderImage - 缺少订单号")
		util.ResponseError(c, 400, "缺少订单号")
		return
	}

	userID := c.MustGet("userID").(uint64)
	util.GetLogger().Info("UploadOrderImage - 从JWT获取用户ID", util.Uint64Field("user_id", userID))
	
	user, err := repository.GetUserByID(userID)
	if err != nil {
		util.GetLogger().Error("UploadOrderImage - 用户不存在", zap.Error(err), util.Uint64Field("user_id", userID))
		util.ResponseError(c, 400, "用户不存在")
		return
	}
	util.GetLogger().Info("UploadOrderImage - 用户查询成功", util.StringField("phone", user.Phone))
	userPhone := user.Phone

	timestamp := time.Now().Format("20060102150405")
	fileName := fmt.Sprintf("%s_%s%s", req.OrderNo, timestamp, ext)
	util.GetLogger().Info("UploadOrderImage - 生成文件名", util.StringField("file_name", fileName))

	uploadPath := filepath.Join(config.AppConfig.ImageUploadPath, userPhone, "order")
	util.GetLogger().Info("UploadOrderImage - 上传目录", util.StringField("upload_path", uploadPath))

	err = os.MkdirAll(uploadPath, os.ModePerm)
	if err != nil {
		util.GetLogger().Error("UploadOrderImage - 创建目录失败", zap.Error(err), util.StringField("upload_path", uploadPath))
		util.ResponseError(c, 500, "创建目录失败")
		return
	}

	filePath := filepath.Join(uploadPath, fileName)
	util.GetLogger().Info("UploadOrderImage - 保存文件", util.StringField("file_path", filePath))

	err = c.SaveUploadedFile(file, filePath)
	if err != nil {
		util.GetLogger().Error("UploadOrderImage - 保存文件失败", zap.Error(err), util.StringField("file_path", filePath))
		util.ResponseError(c, 500, "上传失败")
		return
	}

	url := fmt.Sprintf("/uploads/%s/order/%s", userPhone, fileName)
	fullUrl := util.GetFullImageURL(url)
	util.GetLogger().Info("UploadOrderImage - 上传成功", util.StringField("url", fullUrl))
	
	result := gin.H{
		"url": fullUrl,
		"type": req.ImageType,
		"order_no": req.OrderNo,
	}

	util.ResponseSuccess(c, result)
}
