#!/usr/bin/env bash

if [ -z "${1}" ]; then
  target=prometheus
else
  target=$1
fi

source .env

# Configure promtheus

yes | cp -i prometheus/config/prometheus.yml.example prometheus/config/prometheus.yml
sed -r -i "s|__archeddar__|${ARCHEDDAR_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__alpirmigiano__|${ALPIRMIGIANO_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__fromaggo__|${FROMAGGO_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__akasha__|${AKASHA_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__archeese__|${ARCHEESE_URL}|g" prometheus/config/prometheus.yml

sed -r -i "s|__archeddar_agent__|${ARCHEDDAR_AGENT}|g" prometheus/config/prometheus.yml
sed -r -i "s|__fromaggo_agent__|${FROMAGGO_AGENT}|g" prometheus/config/prometheus.yml
sed -r -i "s|__akasha_agent__|${AKASHA_AGENT}|g" prometheus/config/prometheus.yml
sed -r -i "s|__archeese_agent__|${ARCHEESE_AGENT}|g" prometheus/config/prometheus.yml

sed -r -i "s|__ntfy__|${NTFY_BASE_URL}|g" prometheus/config/prometheus.yml

# Configure alertmanager and ntfy-alertmanager

username=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 64)
password=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 64)

yes | cp -i alertmanager/alertmanager.yml.example alertmanager/alertmanager.yml
sed -r -i "s|__DEFAULT_NTFY_USERNAME__|${username}|g" alertmanager/alertmanager.yml
sed -r -i "s|__DEFAULT_NTFY_PASSWORD__|${password}|g" alertmanager/alertmanager.yml

yes | cp -i alertmanager/ntfy-alertmanager.example alertmanager/ntfy-alertmanager
sed -r -i "s|__DEFAULT_NTFY_USERNAME__|${username}|g" alertmanager/ntfy-alertmanager
sed -r -i "s|__DEFAULT_NTFY_PASSWORD__|${password}|g" alertmanager/ntfy-alertmanager
sed -r -i "s|__NTFY_BASE_URL__|${NTFY_BASE_URL}|g" alertmanager/ntfy-alertmanager
sed -r -i "s|__PROMETHEUS_BASE_URL__|${PROMETHEUS_BASE_URL}|g" alertmanager/ntfy-alertmanager

# If there is no node_exporter or cadvisor binary, starts the container

if [ -z "$(which node_exporter)" ] && [ -z "$(which prometheus-node-exporter)" ]; then
  docker compose up -d node_exporter
fi
if [ -z "$(which cadvisor)" ]; then
  docker compose up -d cadvisor
fi

docker compose up -d $target
