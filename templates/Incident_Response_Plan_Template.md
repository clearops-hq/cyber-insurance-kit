# Small Business Incident Response Plan (First-Hour Playbook)
**Company:** `[COMPANY NAME]`  
**Policy Carrier / Breach Hotline:** `[CARRIER NAME — e.g. Coalition / Chubb]` · `[24/7 HOTLINE]`  
**Policy Number:** `[POLICY #]`  
**Last Reviewed:** `[YYYY-MM-DD]`

---

## 1. Golden Rules (First 15 Minutes)
1. **Do NOT power off infected endpoints** (preserves volatile memory for forensic review; disconnect network/Wi-Fi instead).
2. **Call the Cyber Insurance Breach Coach BEFORE negotiating or paying** any ransom or hiring external forensics (unauthorized vendors void coverage).
3. **Move team communications out-of-band** (use pre-approved Signal/WhatsApp group — assume corporate email is compromised).

## 2. Severity Matrix & Escalation SLA
| Severity | Example | Internal Lead | Notify Insurer Within |
| :--- | :--- | :--- | :--- |
| **SEV-1 (Critical)** | Ransomware, Domain Admin compromise, Wire Fraud | `[IT Lead / MSP]` | **Immediate (< 1 hour)** |
| **SEV-2 (High)** | Single M365 mailbox takeover, Phishing click with creds | `[IT Lead / MSP]` | **Within 4 hours** |
| **SEV-3 (Medium)** | Isolated malware blocked by EDR | `[Helpdesk L2]` | Log internally only |

## 3. Containment Checklist (Account Compromise — M365 / Entra ID)
- [ ] Block user sign-in and revoke all active refresh tokens (`Revoke-MgUserSignInSession`)
- [ ] Reset password and remove unauthorized MFA devices
- [ ] Inspect Outlook inbox rules and mail forwarding (`Get-InboxRule`)
- [ ] Export Unified Audit Log (last 30 days) into `Evidence_Folder/`
- [ ] Document timeline for Post-Incident Review (PIR)
