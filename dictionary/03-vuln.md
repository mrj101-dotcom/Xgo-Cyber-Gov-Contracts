# XgoCyberVuln

- **Contract:** `XgoCyberVuln`
- **File:** `contracts/03_XgoCyberVuln.sol`
- **Role:** Coordinator
- **Purpose (plain English):** Vulnerability disclosure: responsible disclosure, triage, fix, closure

## What it does

Vulnerability disclosure: responsible disclosure, triage, fix, closure. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `reportVulnerability(vulnId, severity, detailHash)`
- `updateStatus(vulnId, status)`
- `recordFix(vulnId, fixHash)`

## Events

- `VulnerabilityReported` — emitted whenever the matching state change happens.
- `VulnerabilityStatusChanged` — emitted whenever the matching state change happens.
- `FixRecorded` — emitted whenever the matching state change happens.

## Terms defined

Vulnerability, responsible disclosure, triage, fix hash, severity.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
