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

export HOSTNAME=$(hostname)

yes | cp -i prometheus/agent/config/prometheus.yml.example prometheus/agent/config/prometheus.yml
sed -r -i "s|__prometheus_manager__|${PROMETHEUS_MANAGER}|g" prometheus/agent/config/prometheus.yml
sed -r -i "s|__agent_name__|${AGENT_NAME}|g" prometheus/agent/config/prometheus.yml
sed -r -i "s|__host__|${HOSTNAME}|g" prometheus/agent/config/prometheus.yml
sed -r -i "s|__ip__|${IP}|g" prometheus/agent/config/prometheus.yml

docker compose -f docker-compose-agent.yml up -d $target
