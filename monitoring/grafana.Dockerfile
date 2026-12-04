FROM grafana/grafana:13.3.2

COPY --chown=472:0 monitoring/grafana/provisioning /etc/grafana/provisioning
COPY --chown=472:0 monitoring/grafana/dashboards /var/lib/grafana/dashboards
