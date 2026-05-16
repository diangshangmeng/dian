package controller

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"voucher-platform/config"
	"voucher-platform/model"
	"voucher-platform/service"
	"voucher-platform/util"

	"github.com/gin-gonic/gin"
)

func UploadPaymentCodeImage(c *gin.Context) {
	companyName := c.PostForm("company_name")
	if companyName == "" {
		util.ResponseError(c, 400, "请输入公司名称")
		return
	}

	file, err := c.FormFile("image")
	if err != nil {
		util.ResponseError(c, 400, "请选择图片")
		return
	}

	if file.Size > config.AppConfig.MaxImageSize {
		util.ResponseError(c, 400, "图片超过2MB")
		return
	}

	ext := strings.ToLower(filepath.Ext(file.Filename))
	if ext != ".jpg" && ext != ".jpeg" && ext != ".png" && ext != ".gif" && ext != ".webp" {
		util.ResponseError(c, 400, "图片格式不支持")
		return
	}

	adminID := c.MustGet("adminID").(uint64)
	adminIDUint := uint(adminID)

	uploadPath := filepath.Join(config.AppConfig.ImageUploadPath, "dianshangmeng", "auth")
	err = os.MkdirAll(uploadPath, os.ModePerm)
	if err != nil {
		util.ResponseError(c, 500, "创建目录失败")
		return
	}

	timestamp := time.Now().Format("20060102150405")
	fileName := fmt.Sprintf("%s%s", timestamp, ext)
	filePath := filepath.Join(uploadPath, fileName)

	if err := c.SaveUploadedFile(file, filePath); err != nil {
		util.ResponseError(c, 500, "图片上传失败")
		return
	}

	url := fmt.Sprintf("/uploads/dianshangmeng/auth/%s", fileName)

	image := model.PaymentCodeImage{
		Path:        url,
		CompanyName: companyName,
		FileName:    fileName,
		AdminID:     adminIDUint,
		Size:        file.Size,
	}

	if err := service.CreatePaymentCodeImage(&image); err != nil {
		os.Remove(filePath)
		util.ResponseError(c, 500, "图片保存失败")
		return
	}

	util.ResponseSuccess(c, image)
}

func GetPaymentCodeImageList(c *gin.Context) {
	page := 1
	pageSize := 10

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

	images, total, err := service.GetPaymentCodeImageList(page, pageSize)
	if err != nil {
		util.ResponseBizError(c, err)
		return
	}

	result := gin.H{
		"list":      images,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	}

	util.ResponseSuccess(c, result)
}

func GetPaymentCodeImageDetail(c *gin.Context) {
	idStr := c.Param("id")
	if idStr == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	id, err := strconv.ParseUint(idStr, 10, 64)
	if err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	image, err := service.GetPaymentCodeImageByID(id)
	if err != nil {
		util.ResponseBizError(c, util.NewBizError(util.ErrCodePaymentCodeImageNotFound, "付款码图片不存在"))
		return
	}

	util.ResponseSuccess(c, image)
}

func UpdatePaymentCodeImage(c *gin.Context) {
	idStr := c.Param("id")
	if idStr == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	id, err := strconv.ParseUint(idStr, 10, 64)
	if err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	var req struct {
		CompanyName string `json:"company_name"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	image, err := service.GetPaymentCodeImageByID(id)
	if err != nil {
		util.ResponseBizError(c, util.NewBizError(util.ErrCodePaymentCodeImageNotFound, "付款码图片不存在"))
		return
	}

	if req.CompanyName != "" {
		image.CompanyName = req.CompanyName
	}

	if err := service.UpdatePaymentCodeImage(image); err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, image)
}

func DeletePaymentCodeImage(c *gin.Context) {
	idStr := c.Param("id")
	if idStr == "" {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	id, err := strconv.ParseUint(idStr, 10, 64)
	if err != nil {
		util.ResponseError(c, 400, "参数错误")
		return
	}

	if err := service.DeletePaymentCodeImage(id); err != nil {
		util.ResponseBizError(c, err)
		return
	}

	util.ResponseSuccess(c, nil)
}
