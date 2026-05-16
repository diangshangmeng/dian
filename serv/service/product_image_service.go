package service

import (
	"voucher-platform/model"
	"voucher-platform/repository"
	"voucher-platform/util"
)

func CreateProductImage(image *model.ProductImage) error {
	return repository.CreateProductImage(image)
}

func BatchCreateProductImages(images []*model.ProductImage) error {
	return repository.BatchCreateProductImages(images)
}

func GetProductImageByID(id uint64) (*model.ProductImage, error) {
	return repository.GetProductImageByID(id)
}

func GetProductImageList(page int, pageSize int, isUsed *bool) ([]model.ProductImage, int64, error) {
	return repository.GetProductImageList(page, pageSize, isUsed)
}

func UpdateProductImage(image *model.ProductImage) error {
	return repository.UpdateProductImage(image)
}

func MarkProductImageAsUsed(id uint64) error {
	image, err := repository.GetProductImageByID(id)
	if err != nil {
		return util.NewBizError(util.ErrCodeImageNotFound, "图片不存在")
	}

	if image.IsUsed {
		return util.NewBizError(util.ErrCodeImageAlreadyUsed, "图片已被使用")
	}

	image.IsUsed = true
	return repository.UpdateProductImage(image)
}

func DeleteProductImage(id uint64) error {
	return repository.DeleteProductImage(id)
}

func BatchDeleteProductImages(ids []uint64) error {
	return repository.BatchDeleteProductImages(ids)
}
