package service

import (
	"context"
	"strings"
	"time"

	"voucher-platform/config"
	"voucher-platform/model"
	"voucher-platform/util"
)

func StartOrderTimeoutChecker() {
	go func() {
		ticker := time.NewTicker(1 * time.Minute)
		defer ticker.Stop()

		for range ticker.C {
			checkTimeoutOrders()
			checkProductTimeout()
		}
	}()
}

func checkProductTimeout() {
	ctx := context.Background()
	now := time.Now()

	var products []model.Product
	config.DB.Where("status IN (?)", []int{1, 4}).Find(&products)

	for _, product := range products {
		if product.Status == 1 && product.OrderTime != nil {
			if now.Sub(*product.OrderTime) >= 15*time.Minute {
				util.GetLogger().Warn("product_payment_timeout",
					util.Uint64Field("product_id", uint64(product.ID)),
					util.StringField("status", "1->2"),
				)
				SetProductStatusLock(uint64(product.ID), "支付超时")
			}
		}

		if product.Status == 4 && product.PayTime != nil {
			if now.Sub(*product.PayTime) >= 30*time.Minute {
				util.GetLogger().Warn("product_confirm_timeout",
					util.Uint64Field("product_id", uint64(product.ID)),
					util.StringField("status", "4->2"),
				)
				SetProductStatusLock(uint64(product.ID), "确认超时")
			}
		}
	}

	_ = ctx
}

func checkTimeoutOrders() {
	ctx := context.Background()
	keys, err := config.RedisClient.Keys(ctx, "order_lock:*").Result()
	if err != nil {
		return
	}

	for _, key := range keys {
		ttl, err := config.RedisClient.TTL(ctx, key).Result()
		if err != nil {
			continue
		}

		if ttl < 0 {
			orderNo := strings.TrimPrefix(key, "order_lock:")
			CancelOrder(orderNo)
		}
	}
}