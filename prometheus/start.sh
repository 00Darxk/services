#!/usr/bin/env bash

source .env

if [ -z "${1}" ]; then
  target=prometheus-agent
  # If there is no binary for the exporter, starts the container
  # an installed binary assumes the exporter service is running
  if [ -z "$(which node_exporter)" ] && [ -z "$(which prometheus-node-exporter)" ]; then
    target="$target node-exporter"
  fi
  if [ -z "$(which cadvisor)" ]; then
    target="$target cadvisor"
  fi
  if [[ $TAILSCALE_EXPORTER_ENABLED == "TRUE" ]] && [ -z "$(which tailscale-exporter)" ]; then
    target="$target tailscale-exporter"
  fi
else
  target=$1
fi

# Configure promtheus

yes | cp -i prometheus/config/prometheus.yml.example prometheus/config/prometheus.yml
sed -r -i "s|__alpirmigiano__|${ALPIRMIGIANO_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__akasha__|${AKASHA_IP}|g" prometheus/config/prometheus.yml
sed -r -i "s|__archeese__|${ARCHEESE_URL}|g" prometheus/config/prometheus.yml
sed -r -i "s|__akasha_agent__|${AKASHA_AGENT}|g" prometheus/config/prometheus.yml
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

docker compose up -d $target
