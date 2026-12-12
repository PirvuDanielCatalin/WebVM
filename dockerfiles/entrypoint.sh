#!/bin/bash
# Start tailscaled in userspace networking mode (required inside WebVM - no TUN device).
if command -v tailscaled &> /dev/null; then
    tailscaled --tun=userspace-networking --socks5-server=localhost:1055 --outbound-http-proxy-listen=localhost:1056 &
    # Wait for tailscaled to become ready
    for i in $(seq 1 10); do
        tailscale status &> /dev/null && break
        sleep 1
    done
    # Authenticate only when a key is provided (e.g. during CI image build).
    # After the first auth, /var/lib/tailscale/tailscaled.state persists in the
    # image, so subsequent boots reconnect as the same node (same IP) without a key.
    if [ -n "$TAILSCALE_AUTH_KEY" ]; then
        tailscale up --auth-key="$TAILSCALE_AUTH_KEY" --hostname=webvm --accept-dns=true || echo "tailscale up failed (continuing without tailnet)"
    fi
fi
exec "$@"
