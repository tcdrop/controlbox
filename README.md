# ControlBox

ControlBox is a sample EEBUS GridGuard implementation that implements these EEBUS use cases:

- EnergyGuard Limitation of Power Consumption (LPC)
- EnergyGuard Limitation of Power Production (LPP)
- MonitoringAppliance Monitoring of Power Consumption (MPC)
- MonitoringAppliance Monitoring of Grid Connection Point (MGCP)

Forked from [vollautomat's eebus-go repository](https://github.com/vollautomat/eebus-go), based on [enbility's eebus-go implementation](https://github.com/enbility/eebus-go).

### Installation & Execution

#### Docker

Runs ControlBox and its frontend in two containers:
```
docker compose up --build
```

Open the UI at http://localhost:7081/, note the local SKI from the log, and continue with
the evcc setup below.

- Certificate and key are created on first start and kept in the `controlbox-data` volume,
  so the local SKI stays the same across restarts. Delete the volume
  (`docker compose down -v`) to start over with a new identity.
- ControlBox uses the host network, because EEBUS discovery relies on mDNS to find remote
  services such as evcc, and it mounts the host's avahi and D-Bus sockets to resolve the
  `.local` hostnames those services advertise. **A running `avahi-daemon` on the host is
  therefore required.**
- The EEBUS/SHIP port is the `command:` argument in `docker-compose.yml`; change it there
  if 4712 is already in use.

The two sections below describe running the same parts natively instead.

#### ControlBox

Run ControlBox:
```
cd /path/to/controlbox
go run . 4712
2025-04-10 16:39:14 INFO  Local SKI: A46D9C217B8F335E921C4FAA087E615C9D2A73F0
```

Note the local SKI which is logged on ControlBox startup. Certificate and key are automatically created and saved.

#### evcc

As of evcc 0.301.0, EEBUS is enabled by default with certificate/key being automatically created, dramatically simplifying setup.

Add ControlBox to the evcc config, e.g. `evcc.yaml`:
```
hems:
  type: eebus
  ski: A46D9C217B8F335E921C4FAA087E615C9D2A73F0 # local SKI of the ControlBox
```

Restarting evcc will automatically connect evcc to the ControlBox.

#### ControlBox Frontend

Install dependencies:
```
cd /path/to/controlbox/frontend
npm install
```

Run web server:
```
npm run dev
```

Open ControlBox UI via web browser URI:
```
http://localhost:7081/
```

<p align="center"><img width="795" height="866" alt="image" src="https://github.com/user-attachments/assets/dc1fb9ff-2b89-4738-9e94-0a7d1f43111c" /></p>


