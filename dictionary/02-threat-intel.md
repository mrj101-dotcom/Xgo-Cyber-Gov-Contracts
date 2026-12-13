# XgoCyberThreatIntel

- **Contract:** `XgoCyberThreatIntel`
- **File:** `contracts/02_XgoCyberThreatIntel.sol`
- **Role:** Analyst
- **Purpose (plain English):** Threat intelligence records: indicator hashes, severity, source, expiry

## What it does

Threat intelligence records: indicator hashes, severity, source, expiry. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `addIndicator(type, indicatorHash, severity, sourceId, expiresAt)`
- `revokeIndicator(indicatorId)`
- `renewIndicator(indicatorId, newExpiresAt)`
- `isActive(indicatorId)`

## Events

- `IndicatorAdded` — emitted whenever the matching state change happens.
- `IndicatorRevoked` — emitted whenever the matching state change happens.
- `IndicatorRenewed` — emitted whenever the matching state change happens.

## Terms defined

Indicator, indicator type, indicator hash, source, expiry, false positive.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
