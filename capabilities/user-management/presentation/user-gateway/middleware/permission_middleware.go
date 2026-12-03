package middleware

import (
	"github.com/gofiber/fiber/v2"
	"tmossDev.github.com/eco-system/capabilities/user-management/domain/user/service"
)

func IsAuthorized(c *fiber.Ctx, page string, service service.UserService) error {
	jwt := c.Cookies("jwt")

	err := service.IsAuthorized(jwt, page)
	if err != nil {
		return err
	}

	return nil
}
