# Dictionary Index — Cyber Security Government Contracts

One file per contract, each self-contained. All entries were written from the actual `.sol` files.

| # | Entry | Contract | One-line summary |
|---|-------|----------|------------------|
| 01 | [01-incident.md](01-incident.md) | `XgoCyberIncident` | Cyber incident reporting and response log |
| 02 | [02-threat-intel.md](02-threat-intel.md) | `XgoCyberThreatIntel` | Threat intelligence records: indicator hashes, severity, source, expiry |
| 03 | [03-vuln.md](03-vuln.md) | `XgoCyberVuln` | Vulnerability disclosure: responsible disclosure, triage, fix, closure |
| 04 | [04-audit.md](04-audit.md) | `XgoCyberAudit` | Security audit log: audits, findings, remediation, auditor |
| 05 | [05-access.md](05-access.md) | `XgoCyberAccess` | Access control registry: roles and permissions for government systems |
| 06 | [06-compliance.md](06-compliance.md) | `XgoCyberCompliance` | Compliance: standards, checks, evidence hashes, pass/fail, deadlines |
| 07 | [07-breach.md](07-breach.md) | `XgoCyberBreach` | Breach notification records: scope hash, notification dates, remediation |
| 08 | [08-cert.md](08-cert.md) | `XgoCyberCert` | Security certifications: issuer, scope, expiry, revocation |
| 09 | [09-supply-chain.md](09-supply-chain.md) | `XgoCyberSupplyChain` | Supply chain security: vendors, component hashes, risk, approval |
| 10 | [10-response.md](10-response.md) | `XgoCyberResponse` | Incident response: playbooks, team assignments, actions, after-action review |

- [glossary-a-z.md](glossary-a-z.md) — A–Z glossary in plain English.

## How the system fits together

Threat Intel (02) and Vuln (03) record what is known. Incident (01) is reported when something happens, Response (10) runs the playbook, Access (05) controls who may act, Compliance (06) and Audit (04) check the system, Breach (07) records exposure and notification, Cert (08) records certifications, and SupplyChain (09) records vendor components and risk.
