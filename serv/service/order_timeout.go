package service

import (
	"context"
	"strings"
	"time"

	"voucher-platform/config"
)

func StartOrderTimeoutChecker() {
	go func() {
		ticker := time.NewTicker(1 * time.Minute)
		defer ticker.Stop()

		for range ticker.C {
			checkTimeoutOrders()
		}
	}()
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