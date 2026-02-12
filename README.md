# AmneziaWG SOCKS5 Proxy Dockerized

This project provides a Dockerized version of **awgproxy**, a userspace AmneziaWG implementation that acts as a SOCKS5 proxy.
This allows you to route specific application traffic through an AmneziaWG tunnel without needing to configure a VPN at the OS level.

## Prerequisites

- Docker installed on your system.
- An AmneziaWG configuration (PrivateKey, PublicKey, Endpoint, and obfuscation parameters).

## Setup

1.  **Configure the Proxy:**
    Edit `awgproxy.conf` and replace the placeholders with your actual VPN credentials. Ensure `BindAddress` remains `0.0.0.0:1080` to allow external connections to the container.

2.  **Build the Image:**
    ```
    docker build -t awgproxy-amnezia .
    ```

## Running the Container

Use the following command to start the proxy. Replace `127.0.0.1` with your server local IP.

```bash
docker run -d \
  --name=awgproxy \
  --restart=unless-stopped \
  --cap-add=NET_ADMIN \
  --device=/dev/net/tun:/dev/net/tun \
  -p 127.0.0.1:1080:1080/tcp \
  awgproxy-amnezia

```

## Usage

Once the container is running, configure your applications (e.g., Firefox, Telegram) to use the SOCKS5 proxy:

* **Host:** `127.0.0.1` (or your server's IP)
* **Port:** `1080`
