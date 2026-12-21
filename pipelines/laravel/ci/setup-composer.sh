#!/bin/sh
set -eu
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $PHPIZE_DEPS ca-certificates curl libonig-dev libxml2-dev unzip
CPPFLAGS="${CPPFLAGS:-${PHP_CPPFLAGS:-}} -I/usr/src/php -I/usr/src/php/ext/lexbor" docker-php-ext-install dom mbstring xml xmlwriter
curl --fail --silent --show-error --location https://getcomposer.org/download/2.10.1/composer.phar --output /usr/local/bin/composer
chmod 0755 /usr/local/bin/composer
composer --version
