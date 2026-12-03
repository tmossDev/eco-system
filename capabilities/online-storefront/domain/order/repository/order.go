package repository

import "tmossDev.github.com/eco-system/capabilities/online-storefront/domain/order/model"

type OrderRepository interface {
	Checkout(userID uint64) (*model.OrderResponse, error)
	ListOrders(userID uint64) ([]model.OrderResponse, error)
}
