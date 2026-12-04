#!/bin/sh
set -eu

: "${PROMETHEUS_TOKEN:?PROMETHEUS_TOKEN must be set}"
sed "s|__PROMETHEUS_TOKEN__|${PROMETHEUS_TOKEN}|g" \
  /etc/prometheus/prometheus.yml.template > /tmp/prometheus.yml

exec /bin/prometheus \
  --config.file=/tmp/prometheus.yml \
  --storage.tsdb.path=/prometheus \
  --storage.tsdb.retention.time=15d \
  --web.listen-address=0.0.0.0:9090
