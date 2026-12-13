# XgoCyberCompliance

- **Contract:** `XgoCyberCompliance`
- **File:** `contracts/06_XgoCyberCompliance.sol`
- **Role:** Officer
- **Purpose (plain English):** Compliance: standards, checks, evidence hashes, pass/fail, deadlines

## What it does

Compliance: standards, checks, evidence hashes, pass/fail, deadlines. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `scheduleCheck(standardId, systemId, dueAt)`
- `recordCheck(checkId, result, evidenceHash)`
- `isOverdue(checkId)`

## Events

- `CheckScheduled` — emitted whenever the matching state change happens.
- `CheckRecorded` — emitted whenever the matching state change happens.

## Terms defined

Standard, compliance check, evidence hash, pass, fail, overdue, deadline.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
