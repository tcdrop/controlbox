ARG GO_VERSION=1.25

FROM golang:${GO_VERSION}-bookworm AS build

WORKDIR /src
COPY . ./
RUN go build -o /out/controlbox .

FROM debian:bookworm-slim

# Enable mDNS NSS to allow remote service discovery. To connect, libnss-mdns
# and the host's avahi/D-Bus sockets (see docker-compose.yml) are needed.
# musl/Alpine has no NSS support, which is why the runtime image is Debian.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libnss-mdns ca-certificates \
    && sed -i 's/^hosts:.*/hosts: files mdns4_minimal [NOTFOUND=return] dns/' /etc/nsswitch.conf

COPY --from=build /out/controlbox /usr/local/bin/controlbox

WORKDIR /data

# 4712: EEBUS/SHIP, 7080: web server + /ws websocket
EXPOSE 4712 7080

ENTRYPOINT ["controlbox"]
CMD ["4712"]
