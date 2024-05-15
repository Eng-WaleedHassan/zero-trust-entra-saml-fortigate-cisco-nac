# Phased Zero Trust NAC Rollout
1. Never enable 802.1X Closed Mode on day one. Deploy `catalyst-8021x-monitor-mode.cfg` for 14 days and inspect `Export-8021X-NPSAuditLog.ps1` daily to catch printers, scanners, and legacy endpoints.
2. Push AD CS Machine Certificates to all corporate laptops via GPO/Intune SCEP.
3. Cutover floor by floor to `catalyst-8021x-closed-mode.cfg` while enabling Entra SAML MFA on FortiGate SSL-VPN.
