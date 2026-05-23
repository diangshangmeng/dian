package util

import (
	"strings"

	"voucher-platform/config"
)

func GetFullImageURL(path string) string {
	if path == "" {
		return ""
	}
	if strings.HasPrefix(path, "http://") || strings.HasPrefix(path, "https://") {
		return path
	}
	return config.AppConfig.ServerURL + path
}
