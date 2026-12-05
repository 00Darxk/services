#

To connect to qBittorrent from clients, inside the docker network, either use the service name `tailscale-qbittorrent` or the full `qbittorrent.qbittorrent_qbittorrent-internal`. If a client is using Tailscale, it will resolve to the qBittorrent machine on the tailnet over the internal docker network.
