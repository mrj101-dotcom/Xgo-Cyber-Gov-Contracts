# XgoCyberAccess

- **Contract:** `XgoCyberAccess`
- **File:** `contracts/05_XgoCyberAccess.sol`
- **Role:** Admin
- **Purpose (plain English):** Access control registry: roles and permissions for government systems

## What it does

Access control registry: roles and permissions for government systems. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `grantAccess(user, systemId, role, expiresAt)`
- `revokeAccess(grantId)`
- `renewAccess(grantId, newExpiresAt)`
- `isAuthorized(user, systemId, minimumRole)`

## Events

- `AccessGranted` — emitted whenever the matching state change happens.
- `AccessRevoked` — emitted whenever the matching state change happens.
- `AccessRenewed` — emitted whenever the matching state change happens.

## Terms defined

Grant, role, system, permission, authorisation, expiry.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
