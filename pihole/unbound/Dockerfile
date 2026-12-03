FROM alpine

RUN apk update && apk add --no-cache \
    unbound \
    wget \
    bind-tools \
    dnssec-root


ADD https://www.internic.net/domain/named.root /var/lib/unbound/root.hints
RUN chmod +r /var/lib/unbound/root.hints
# RUN unbound-anchor -a /var/lib/unbound/root.key

# RUN (rc=$(sed -r 's|100.100.100.100|127.0.0.11|g' /etc/resolv.conf) \
#     echo "$rc" > /etc/resolv.conf)

ENV GOBIN=/opt/go/bin
ENV PATH="$PATH:$GOBIN"

RUN apk add go \
 && go install github.com/letsencrypt/unbound_exporter@latest

RUN apk add supervisor \
 && mkdir -p /var/log/supervisor
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 5335
EXPOSE 9167

ENTRYPOINT ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
