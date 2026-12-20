# Servidor de laboratorio: Docker y un usuario "deploy" que entra por SSH con clave
FROM docker:dind
RUN apk add --no-cache openssh-server \
    && adduser -D -s /bin/sh deploy \
    && passwd -u deploy \
    && addgroup deploy docker 2>/dev/null || (addgroup -S docker && addgroup deploy docker)
COPY arrancar.sh /usr/local/bin/arrancar.sh
RUN chmod 755 /usr/local/bin/arrancar.sh
EXPOSE 22 80
ENTRYPOINT ["/usr/local/bin/arrancar.sh"]
