package main

import (
	"fmt"

	"github.com/gin-gonic/gin"
	"voucher-platform/config"
	"voucher-platform/controller"
	"voucher-platform/middleware"
	"voucher-platform/model"
	"voucher-platform/service"
	"voucher-platform/util"
)

func main() {
	err := config.LoadConfig()
	if err != nil {
		fmt.Printf("加载配置失败: %v\n", err)
		return
	}

	err = config.InitDB()
	if err != nil {
		fmt.Printf("初始化数据库失败: %v\n", err)
		return
	}
	defer config.DB.Close()

	config.InitRedis()

	err = model.AutoMigrate()
	if err != nil {
		fmt.Printf("数据库迁移失败: %v\n", err)
		return
	}

	service.StartOrderTimeoutChecker()

	err = util.RegisterCustomValidators()
	if err != nil {
		fmt.Printf("注册自定义验证器失败: %v\n", err)
		return
	}

	r := gin.Default()

	r.Use(middleware.CORSMiddleware())
	r.Use(middleware.RateLimitMiddleware(30, 60))

	r.Static("/uploads", "./uploads")

	auth := r.Group("/api/auth")
	{
		auth.POST("/send-code", controller.SendCode)
		auth.POST("/register", controller.Register)
		auth.POST("/login", controller.Login)
	}

	upload := r.Group("/api/upload")
	{
		upload.POST("/image", controller.UploadImage)
		upload.POST("/auth-image", middleware.JWTMiddleware(), middleware.UserStatusCheckMiddleware(), controller.UploadAuthImage)
		upload.POST("/order-image", middleware.JWTMiddleware(), middleware.UserStatusCheckMiddleware(), controller.UploadOrderImage)
	}

	r.POST("/api/admin/login", controller.AdminLogin)

	admin := r.Group("/api/admin")
	admin.Use(middleware.AdminJWTMiddleware())
	{
		admin.GET("/user/pending", controller.GetPendingUsers)
		admin.POST("/user/audit", controller.AuditUser)
		admin.GET("/user/list", controller.GetAllUsers)
		admin.POST("/user/setStatus", controller.SetUserStatus)
		admin.POST("/user/reset-pwd", controller.ResetUserPassword)
		admin.GET("/order/list", controller.GetAllOrders)
		admin.POST("/order/cancel", controller.AdminCancelOrder)
		admin.GET("/coupon/list", controller.GetCouponList)
		admin.GET("/coupon/detail", controller.GetCouponDetail)
	}

	user := r.Group("/api/user")
	user.Use(middleware.JWTMiddleware())
	user.Use(middleware.UserStatusCheckMiddleware())
	{
		user.POST("/auth/submit", controller.SubmitAuth)
		user.GET("/auth/status", controller.GetAuthStatus)
	}

	coupon := r.Group("/api/coupon")
	coupon.Use(middleware.JWTMiddleware())
	coupon.Use(middleware.UserStatusCheckMiddleware())
	{
		coupon.POST("/add", controller.AddCoupon)
		coupon.GET("/my", controller.GetMyCoupons)
	}

	listing := r.Group("/api/listing")
	listing.Use(middleware.JWTMiddleware())
	listing.Use(middleware.UserStatusCheckMiddleware())
	{
		listing.POST("/create", controller.CreateListing)
		listing.GET("/list", controller.GetListingList)
		listing.GET("/my", controller.GetMyListings)
	}

	order := r.Group("/api/order")
	order.Use(middleware.JWTMiddleware())
	order.Use(middleware.UserStatusCheckMiddleware())
	{
		order.POST("/create", controller.CreateOrder)
		order.POST("/upload-voucher", controller.UploadVoucher)
		order.POST("/confirm", controller.ConfirmOrder)
		order.GET("/my-buy", controller.GetMyBuyOrders)
		order.GET("/my-sell", controller.GetMySellOrders)
		order.GET("/detail", controller.GetOrderDetail)
	}

	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"status": "ok",
		})
	})

	port := fmt.Sprintf(":%s", config.AppConfig.ServerPort)
	fmt.Printf("服务启动成功，监听端口: %s\n", port)
	r.Run(port)
}
