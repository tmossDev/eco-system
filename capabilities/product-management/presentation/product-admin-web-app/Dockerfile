FROM nginx:1.31.9-alpine

COPY capabilities/product-management/presentation/product-admin-web-app/dist/product-admin-web-app/browser /usr/share/nginx/html
COPY capabilities/product-management/presentation/product-admin-web-app/storybook-static /usr/share/nginx/html/storybook
RUN mkdir -p /usr/share/nginx/html/assets

EXPOSE 80
