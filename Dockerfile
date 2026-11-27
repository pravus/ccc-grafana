FROM alpine:3 AS builder

ARG GRAFANA_VERSION=13.3.2
ARG GRAFANA_SHA256=985f731bd65b896ba2f10c4a5fee46e2d4fe0dfb9118a6ada67aab6b46711fee

RUN apk add --no-cache curl

WORKDIR /opt

RUN curl -fsSLO "https://dl.grafana.com/enterprise/release/grafana-enterprise-${GRAFANA_VERSION}.linux-amd64.tar.gz" \
 && echo "${GRAFANA_SHA256}  grafana-enterprise-${GRAFANA_VERSION}.linux-amd64.tar.gz" | sha256sum -cw - \
 && tar -xzvf "grafana-enterprise-${GRAFANA_VERSION}.linux-amd64.tar.gz" \
 && mv "grafana-${GRAFANA_VERSION}" grafana \
 && rm "grafana-enterprise-${GRAFANA_VERSION}.linux-amd64.tar.gz"


FROM alpine:3

RUN apk upgrade --no-cache \
 && apk add --no-cache ca-certificates gcompat libc6-compat tzdata \
 && ln -s /lib/libc.so.6 /usr/lib/libresolv.so.2 \
 && addgroup -S -g 472 grafana \
 && adduser -S -u 472 -G grafana -h /opt/grafana -s /sbin/nologin grafana \
 && mkdir -p /opt/grafana/data /opt/grafana/logs /opt/grafana/plugins /etc/grafana \
 && chown -R grafana:grafana /opt/grafana /etc/grafana

WORKDIR /opt/grafana

COPY --from=builder --chown=grafana:grafana /opt/grafana /opt/grafana
COPY --chmod=755 entrypoint /entrypoint
COPY --chown=grafana:grafana grafana /home/grafana
COPY --chown=root:root root /root

ENV PATH="/opt/grafana/bin:${PATH}" \
    GF_PATHS_HOME="/opt/grafana" \
    GF_PATHS_DATA="/opt/grafana/data" \
    GF_PATHS_LOGS="/opt/grafana/logs" \
    GF_PATHS_PLUGINS="/opt/grafana/plugins" \
    GF_PATHS_PROVISIONING="/etc/grafana/provisioning"

USER grafana

EXPOSE 3000

ENTRYPOINT ["/entrypoint"]
