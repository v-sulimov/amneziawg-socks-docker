# Stage 1: Build awgproxy
FROM golang:1.23-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git make gcc musl-dev

WORKDIR /app

# Clone the AWGProxy
RUN git clone --branch master https://github.com/dima424658/awgproxy.git . && \
    go mod download

# Build the binary manually – the Makefile has no 'build' target
RUN go build -o awgproxy ./cmd/awgproxy

# Stage 2: Minimal runtime
FROM alpine:latest

RUN apk --no-cache add ca-certificates tzdata

# Create a dedicated user and group
RUN addgroup -g 1000 -S awgproxy && \
    adduser -u 1000 -S awgproxy -G awgproxy

# Create a directory for config and make it owned by the user
RUN mkdir -p /etc/awgproxy && \
    chown awgproxy:awgproxy /etc/awgproxy

WORKDIR /etc/awgproxy

# Copy the binary from builder
COPY --from=builder /app/awgproxy /usr/local/bin/awgproxy

# Copy your AmneziaWG configuration file (must be in build context)
COPY awgproxy.conf ./awgproxy.conf

# Set correct ownership of the config file
RUN chown awgproxy:awgproxy ./awgproxy.conf

# Expose SOCKS5 port – must match BindAddress in config (use 0.0.0.0 inside container)
EXPOSE 1080/tcp

USER awgproxy

CMD ["awgproxy", "-c", "./awgproxy.conf"]
