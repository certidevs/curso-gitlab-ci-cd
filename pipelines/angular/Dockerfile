FROM nginx:1.29.4-alpine
COPY dist/angular-receta/browser/ /usr/share/nginx/html/
COPY ci/nginx-entrypoint.sh /usr/local/bin/nginx-entrypoint
RUN chmod +x /usr/local/bin/nginx-entrypoint
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/nginx-entrypoint"]
