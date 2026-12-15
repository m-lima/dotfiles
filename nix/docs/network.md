# Web traffic network

## External

The firewall and router allow port 80 and 443. However, for TLS, it remaps the incoming 443 traffic to a special port internally. Only one host is the gateway for web traffic into the internal network.

## Internal

The web servers in each internal host serve 80, 443, and the special port.
Port 80 is what it is, nothing special.
Port 443 is used solely for internal traffic and requests, so that the host can be reached internally with TLS without having to specify the special port.
The special port serves proxy_protocol traffic.

The gateway is responsible for serving a stream that either redirects to the local host or to other hosts in the internal network using proxy_protocol.

## Proxy protocol

Because nginx uses the Host header for routing, it needs to decrypt and terminate the TLS connection in the frontend. For that, it needs a lightweight protocol to inject the original request information. This is the proxy protocol.

# WiFi

The wifi configuration uses `wpa_supplicant` to connect. It's configuration can be generated with:

```
$ wpa_passphrase "<SSID>" "<passphrase>"
```

This file can then be fed to the `wifi.mod.nix` module for configuring the WiFi

# Tailscale

The tailnet is controlled by headscale. Where the control plane is defined in `headscale.mod.nix`

## Registering a node

```
$ sudo tailscale up --login-server https://<HEADSCALE_SERVER> --accept-routes
```

In this case, `--accept-routes` allows the node to access LAN IPs that are reachable from a node.

To check which routes are advertised, run `sudo headscale nodes list-routes`

## Boot time

To enable unlocking of LUKS through the tailnet, a few steps are required. It is good practice to restrict the initrd of the locked node so that it can only accept connections throught the tailnet. `headscale.mod.nix` already defines a tag for that: `initrd`

On the client (note the lack of **sude** to avoid clashing with the domain resolution of the host):

```
$ md /tmp/initrd-ts
$ tailscaled \
  --tun=userspace-networking \
  --port=0 \
  --statedir=/tmp/initrd-ts \
  --state=/tmp/initrd-ts/tailscaled.state \
  --socket=/tmp/initrd-ts/tailscaled.sock
```

Then, on a separate shell:

```
$ tailscale --socket=/tmp/initrd-ts/tailscaled.sock up --hostname="<HOST>-initrd" --login-server=<HEADSCALE_SERVER> --advertise-tags=tag:initrd
```

Then follow the steps from the prompt. It is fine to pass a `--user` in the register command. That will be thrown away and the tag will live on. This can be verified with:

```
$ sudo headscale nodes list
```
