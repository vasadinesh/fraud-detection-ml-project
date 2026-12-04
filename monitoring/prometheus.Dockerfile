FROM prom/prometheus:v3.16.0

COPY monitoring/prometheus.yml /etc/prometheus/prometheus.yml.template
COPY monitoring/start-prometheus.sh /usr/local/bin/start-prometheus.sh

USER root
RUN chmod +x /usr/local/bin/start-prometheus.sh
USER nobody

ENTRYPOINT ["/usr/local/bin/start-prometheus.sh"]
