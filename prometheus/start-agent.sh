#!/usr/bin/env bash

if [ -z "${1}" ]; then
  target=prometheus-agent
else
  target=$1
fi

source .env

export IP=$(ip address show dev ${IF} | grep -oP '(?:\b\.?(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){4}' | head -1)
export HOSTNAME=$(hostname)

yes | cp -i prometheus/agent/config/prometheus.yml.example prometheus/agent/config/prometheus.yml
sed -r -i "s|__archeddar__|${IP}|g" prometheus/agent/config/prometheus.yml

# If there is no node_exporter or cadvisor binary, starts the container

if [ -z "$(which node_exporter)" ] && [ -z "$(which prometheus-node-exporter)" ]; then
  docker compose -f docker-compose-agent.yml up -d node_exporter
fi
if [ -z "$(which cadvisor)" ]; then
  docker compose -f docker-compose-agent.yml up -d cadvisor
fi

docker compose -f docker-compose-agent.yml up -d $target
