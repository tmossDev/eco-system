package model

import sharedProductModel "tmossDev.github.com/eco-system/shared/backend/package/product/model"

// ProductResponse remains available to product-management's internal callers,
// while the actual wire contract is owned by shared code at the capability
// boundary.
type ProductResponse = sharedProductModel.ProductResponse
type ProductPhoto = sharedProductModel.ProductPhoto
