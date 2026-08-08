#!/bin/bash
set -euo pipefail

dnf install -y docker
systemctl enable --now docker

mkdir -p /opt/mosquitto/config
cat > /opt/mosquitto/config/mosquitto.conf <<'EOF'
persistence true
listener 1883 0.0.0.0
allow_anonymous true
EOF

docker pull eclipse-mosquitto:latest
docker rm -f mosquitto 2>/dev/null || true
docker run -d --name mosquitto --restart unless-stopped \
  -p 1883:1883 \
  -v /opt/mosquitto/config:/mosquitto/config \
  eclipse-mosquitto:latest
