#!/bin/bash

wget https://dl.influxdata.com/influxdb/releases/influxdb2-2.0.9-linux-arm64.tar.gz
tar xvzf influxdb2-2.0.9-linux-arm64.tar.gz
sudo cp influxdb2-2.0.9-linux-arm64/{influx,influxd} /usr/local/bin/
sudo tee /lib/systemd/system/influxdb.service << EOF
[Unit]
Description=InfluxDB 2.0 service file.
Documentation=https://v2.docs.influxdata.com/v2.0/get-started/
After=network-online.target

[Service]
User=root
Group=root
ExecStart=/usr/local/bin/influxd
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable influxdb.service
sudo systemctl start influxdb.service

## Grafana installation

sudo yum install -y https://dl.grafana.com/oss/release/grafana-10.0.2-1.aarch64.rpm
sudo /bin/systemctl daemon-reload
sudo /bin/systemctl enable grafana-server.service
sudo /bin/systemctl start grafana-server.service

## Prometheus installation
wget https://github.com/prometheus/prometheus/releases/download/v2.45.0/prometheus-2.45.0.linux-arm64.tar.gz
tar xvzf prometheus-2.45.0.linux-arm64.tar.gz
sudo mv prometheus-2.45.0.linux-arm64 /usr/local/bin/prometheus
sudo tee /lib/systemd/system/prometheus.service << EOF
[Unit]
Description=Prometheus server
Documentation=https://prometheus.io/docs/introduction/overview/
After=network-online.target

[Service]
User=root
Group=root
ExecStart=/usr/local/bin/prometheus/prometheus \
    --config.file /usr/local/bin/prometheus/prometheus.yml \
    --storage.tsdb.path /usr/local/bin/prometheus/ \
    --web.console.templates=/usr/local/bin/prometheus/consoles \
    --web.console.libraries=/usr/local/bin/prometheus/console_libraries
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo /bin/systemctl daemon-reload
sudo /bin/systemctl enable prometheus.service
sudo /bin/systemctl start prometheus.service

sudo yum install amazon-cloudwatch-agent -y
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c ssm:${cloudwatch}