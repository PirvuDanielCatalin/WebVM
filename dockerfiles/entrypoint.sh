#!/bin/bash
# Start tailscaled in userspace networking mode (required inside WebVM - no TUN device).
if command -v tailscaled &> /dev/null; then
    # Drop any stale marker from a previous boot (baked into the exported image).
    rm -f /tmp/.tailscale_up
    tailscaled --tun=userspace-networking --socks5-server=localhost:1055 --outbound-http-proxy-listen=localhost:1056 &
    # Wait for tailscaled to become ready
    for i in $(seq 1 10); do
        tailscale status &> /dev/null && break
        sleep 1
    done
    # Authenticate only when a key is provided (e.g. during CI image build).
    # After the first auth, /var/lib/tailscale/tailscaled.state persists in the
    # image, so subsequent boots reconnect as the same node (same IP) without a key.
    # On success, touch a marker file so the CI wait step can verify the connection
    # via `docker cp` (which keeps working even after the container has stopped).
    if [ -n "$TAILSCALE_AUTH_KEY" ]; then
        if tailscale up --auth-key="$TAILSCALE_AUTH_KEY" --hostname=danel-webvm --accept-dns=true; then
            touch /tmp/.tailscale_up
        else
            echo "tailscale up failed (continuing without tailnet)"
        fi
    fi
fi
exec "$@"
