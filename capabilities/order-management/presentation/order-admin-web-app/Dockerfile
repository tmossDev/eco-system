FROM nginx:1.31.9-alpine

COPY capabilities/order-management/presentation/order-admin-web-app/dist/order-admin-web-app/browser /usr/share/nginx/html
COPY capabilities/order-management/presentation/order-admin-web-app/storybook-static /usr/share/nginx/html/storybook
RUN mkdir -p /usr/share/nginx/html/assets

EXPOSE 80
