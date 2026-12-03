package repository

import "tmossDev.github.com/eco-system/capabilities/product-management/domain/promotion/model"

type PromotionRepository interface {
	GetPromotionSettings() (*model.PromotionSettings, error)
	UpdatePromotionSettings(settings model.PromotionSettings) error
	Shutdown()
}
