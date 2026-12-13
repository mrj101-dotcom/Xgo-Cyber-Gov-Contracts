# XgoCyberAudit

- **Contract:** `XgoCyberAudit`
- **File:** `contracts/04_XgoCyberAudit.sol`
- **Role:** Auditor
- **Purpose (plain English):** Security audit log: audits, findings, remediation, auditor

## What it does

Security audit log: audits, findings, remediation, auditor. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `startAudit(referenceId, scopeHash)`
- `recordFinding(auditId, severity, detailHash)`
- `remediateFinding(findingId, remediationHash)`
- `completeAudit(auditId)`
- `findingCountFor(auditId)`

## Events

- `AuditStarted` — emitted whenever the matching state change happens.
- `AuditCompleted` — emitted whenever the matching state change happens.
- `FindingRecorded` — emitted whenever the matching state change happens.
- `FindingRemediated` — emitted whenever the matching state change happens.

## Terms defined

Audit, scope hash, finding, remediation, auditor.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
