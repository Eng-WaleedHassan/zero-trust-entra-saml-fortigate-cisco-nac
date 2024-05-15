# Verification & Troubleshooting
- **EAP-TLS Fails with Event 6273**: Check that the NPS Server Certificate has the `Server Authentication` EKU and is trusted by the client workstation's Root CA store.
- **FortiGate SAML Loops Back to Login**: Confirm clock sync (NTP) between FortiGate and Entra ID and verify the Reply URL port (`:10443`) matches Entra Enterprise App settings character-for-character.
