FROM nginx:1.31.9-alpine

COPY capabilities/user-management/presentation/admin-web-app/dist/admin-web-app/browser /usr/share/nginx/html
COPY capabilities/user-management/presentation/admin-web-app/storybook-static /usr/share/nginx/html/storybook
RUN mkdir -p /usr/share/nginx/html/assets

EXPOSE 80
