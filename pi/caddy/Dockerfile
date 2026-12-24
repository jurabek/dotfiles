# Build on a faster machine, then load the image on the Pi:
#   docker build -t caddy_local -f pi/caddy/Dockerfile pi/caddy
#   docker save caddy_local | gzip > caddy_local.tar.gz
# cloudflare v0.2.4 accepts both classic tokens and cfut_/cfat_ tokens.
FROM caddy:builder AS builder

RUN xcaddy build \
    --with github.com/dulli/caddy-wol \
    --with github.com/caddy-dns/duckdns \
    --with github.com/caddy-dns/cloudflare@v0.2.4

FROM caddy:latest

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
