#

To use [`node_exporter`](https://github.com/prometheus/node_exporter) and [`cadvisor`](https://github.com/google/cadvisor) services instead of containers, download the packages or build from source. There is an OpenRC service example for cAdvisor on [`etc/init.d/cadvisor`](etc/init.d/cadvisor), and configuration examples on [`etc/conf.d/`](etc/conf.d). (On Debian the service's config should be placed under `/etc/default/{prometheus-node-exporter,cadvisor}`)

The [`start.sh`](./start.sh) script searches for the service executables, if it does not find them, it starts the container.
