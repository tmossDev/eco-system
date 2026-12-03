package repository

import "tmossDev.github.com/eco-system/capabilities/order-management/domain/order/model"

type OrderRepository interface {
	ListOrders() ([]model.OrderResponse, error)
	GetOrder(orderID uint64) (*model.OrderResponse, error)
	UpdateStatus(orderID uint64, status string) (*model.OrderResponse, error)
}
