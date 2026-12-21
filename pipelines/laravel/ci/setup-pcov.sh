#!/bin/sh
set -eu
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $PHPIZE_DEPS ca-certificates curl
pcov_commit=c96a5742073e1c42e1d519f5b64bcfce28b1c644
curl --fail --silent --show-error --location "https://github.com/krakjoe/pcov/archive/${pcov_commit}.tar.gz" --output /tmp/pcov.tar.gz
mkdir -p /tmp/pcov-src
tar -xzf /tmp/pcov.tar.gz --strip-components=1 -C /tmp/pcov-src
cd /tmp/pcov-src
phpize
./configure --enable-pcov
make -j2
make install
docker-php-ext-enable pcov
php --ri pcov
rm -rf /tmp/pcov-src /tmp/pcov.tar.gz
