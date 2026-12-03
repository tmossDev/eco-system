FROM nginx:1.31.9-alpine

COPY capabilities/online-storefront/presentation/storefront-web-app/dist/storefront-web-app/browser /usr/share/nginx/html
RUN mkdir -p /usr/share/nginx/html/assets

EXPOSE 80
