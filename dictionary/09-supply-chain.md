# XgoCyberSupplyChain

- **Contract:** `XgoCyberSupplyChain`
- **File:** `contracts/09_XgoCyberSupplyChain.sol`
- **Role:** Assessor
- **Purpose (plain English):** Supply chain security: vendors, component hashes, risk, approval

## What it does

Supply chain security: vendors, component hashes, risk, approval. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `registerComponent(vendorId, componentHash, risk)`
- `approveComponent(componentId)`
- `rejectComponent(componentId)`
- `updateRisk(componentId, risk)`

## Events

- `ComponentRegistered` — emitted whenever the matching state change happens.
- `ComponentApproved` — emitted whenever the matching state change happens.
- `ComponentRejected` — emitted whenever the matching state change happens.
- `RiskUpdated` — emitted whenever the matching state change happens.

## Terms defined

Vendor, component hash, risk level, approval, supply chain.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
