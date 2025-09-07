dnf update
dnf install docker

curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m) -o /usr/libexec/docker/cli-plugins/docker-compose

sudo chmod +x /usr/libexec/docker/cli-plugins/docker-compose

systemctl start docker
systemctl enable docker

cat > docker-compose.yml << "EOF1"
#docker compose
---
version: "2.1"
services:
  nginx:
    image: nginx:latest
    container_name: guacprox
    ports:
      - 443:443/tcp
    volumes:
      - ./nginx_conf/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx_conf/cert.pem:/etc/nginx/cert.pem:ro
      - ./nginx_conf/key.pem:/etc/nginx/key.pem:ro
      - ./nginx_conf/dhparam.pem:/etc/nginx/dhparam.pem:ro    
  wstunnel:
    image: ghcr.io/erebe/wstunnel:latest
    container_name: wstunnel
    network_mode: "service:nginx"
    restart: on-failure:5
    entrypoint: ["/home/app/wstunnel", "server", "--restrict-http-upgrade-path-prefix", "mysecret123", "--restrict-to", "localhost:51820", "wss://0.0.0.0:4443"]
EOF1

docker compose up -d
