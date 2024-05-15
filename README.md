# Zero Trust Access: Microsoft Entra ID + Fortinet FortiGate + Cisco 802.1X NAC

Unified identity-driven network access architecture connecting **Microsoft Entra ID (SAML SSO + Conditional Access MFA)**, **Windows Server NPS & AD CS PKI (EAP-TLS RADIUS)**, **Fortinet FortiGate (SSL-VPN SAML + FSSO User-Aware Policies)**, and **Cisco Catalyst Access Switches (IEEE 802.1X + MAB + Dynamic VLAN Assignment)**.

Whether a user plugs an ethernet cable into a branch Cisco switch or connects remotely over FortiGate SSL-VPN, access is granted strictly by verified identity, certificate/device posture, and Active Directory / Entra ID security group membership.

## Reference Architecture

![Zero Trust NAC Architecture](docs/images/architecture.png)

## Implementation Workflow

![Zero Trust Rollout Flow](docs/images/deployment-flow.png)

## Dynamic Access Matrix

| Identity / Device Posture | Auth Method | Enforcement Point | Assigned Network / Portal |
| :--- | :--- | :--- | :--- |
| Domain-Joined Corp Laptop | EAP-TLS (AD CS Machine Cert) | Cisco Catalyst + NPS | `VLAN 30` (Corp Users) |
| Authorized Printer / Non-802.1X | MAB (MAC Allowlist in AD) | Cisco Catalyst + NPS | `VLAN 35` (IoT / Printers) |
| Unknown / Rogue Device | Failed 802.1X & MAB | Cisco Catalyst | `VLAN 999` (Quarantine / Blocked) |
| Remote Corporate User | Entra ID SAML + MFA + CA | FortiGate SSL-VPN | Split-Tunnel to ERP/Apps Only |

## Repository Structure

```text
zero-trust-entra-saml-fortigate-cisco-nac/
├── microsoft-identity-nps/
│   ├── CA-FortiGate-SSLVPN-Require-MFA-Compliant.json # Entra ID Conditional Access JSON for VPN
│   ├── Configure-NPS-Cisco-RADIUS.ps1                 # Registers Cisco switches as RADIUS clients & policies
│   └── Export-8021X-NPSAuditLog.ps1                   # Parses NPS security events (6272/6273) for failures
├── fortinet-fortigate/
│   ├── sslvpn-entra-saml-mfa.conf                     # FortiOS SAML IdP binding, DTLS, TLS 1.2/1.3, split-tunnel
│   └── fsso-identity-firewall-policies.conf           # FSSO AD-group-aware Zero-Trust firewall rules
├── cisco-networking/
│   ├── catalyst-8021x-monitor-mode.cfg                # Safe Phase-1 Monitor Mode (audit before blocking)
│   └── catalyst-8021x-closed-mode.cfg                 # Production Phase-2 Closed Mode + Dynamic VLAN
└── docs/
    ├── deployment-guide.md
    └── verification-and-troubleshooting.md
```

## Verification Commands

```text
# Cisco Catalyst Switch
show authentication sessions interface Gi1/0/10 details
show dot1x all summary

# FortiGate CLI
diagnose debug application samld -1
diagnose debug authd fsso list
```


## Operational Notes from Production

- When binding FortiGate SSL-VPN to Entra ID SAML, keep a dedicated local break-glass admin profile restricted to the management interface so a tenant Conditional Access misconfiguration never locks out firewall recovery.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

End-to-end multi-vendor enterprise blueprint integrating Microsoft (Azure / Entra ID / AD CS / Intune / M365) with Fortinet FortiGate HA perimeter/SD-WAN and Cisco Catalyst/Edge switching & routing—reflecting real KSA & Egypt corporate infrastructure.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Microsoft Stack** | Azure Subscription (UAE North/West Europe), Entra ID P1/P2, Windows Server 2022 AD/NPS/PKI |
| **Fortinet Stack** | FortiGate HA pair (FortiOS 7.2/7.4) with SD-WAN, IPsec, SAML/LDAPS/FSSO |
| **Cisco Stack** | Cisco Catalyst 9500/9300 (IOS-XE 17.9+) for Core OSPF/HSRP, 802.1X NAC, QoS, L2 Security |
| **Ports** | TCP 443 (Azure/SAML), UDP 500/4500 (IPsec), TCP 179 (BGP), TCP 636 (LDAPS), UDP 1812/1813 (RADIUS) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/zero-trust-entra-saml-fortigate-cisco-nac.git
   cd zero-trust-entra-saml-fortigate-cisco-nac
   ```
2. **Stage & Apply Network/Firewall Configurations:**
   Take a full configuration backup first, update site IPs/ASNs/PSKs in `cisco-networking/catalyst-8021x-closed-mode.cfg`, `cisco-networking/catalyst-8021x-monitor-mode.cfg`, `fortinet-fortigate/fsso-identity-firewall-policies.conf`, and apply during the Friday 02:00–05:00 maintenance window.
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\microsoft-identity-nps\Configure-NPS-Cisco-RADIUS.ps1
   .\microsoft-identity-nps\Export-8021X-NPSAuditLog.ps1
   ```
4. **Import Policies, Queries & Dashboards:**
   Import `microsoft-identity-nps/CA-FortiGate-SSLVPN-Require-MFA-Compliant.json` into Microsoft Sentinel / Defender XDR / Entra ID / Intune / Grafana and validate in Report-Only / Audit mode before enforcement.

## Post-Deployment Verification Commands

```bash
Azure/Windows: Verify Bicep what-if/deployment, AD/Entra sync, and PowerShell audit scripts
FortiGate: get router info bgp summary && diagnose vpn ike gateway list && diagnose sys sdwan health-check
Cisco: show ip ospf neighbor && show authentication sessions && show policy-map interface
```

## KSA & Egypt Multi-Site Topology & IP Plan

![zero-trust-entra-saml-fortigate-cisco-nac Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
