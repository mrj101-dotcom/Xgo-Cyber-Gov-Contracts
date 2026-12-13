# XgoCyberIncident

- **Contract:** `XgoCyberIncident`
- **File:** `contracts/01_XgoCyberIncident.sol`
- **Role:** Responder
- **Purpose (plain English):** Cyber incident reporting and response log

## What it does

Cyber incident reporting and response log. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `reportIncident(referenceId, severity, detailHash)`
- `assignResponder(incidentId, responder)`
- `updateStatus(incidentId, status)`
- `logResponse(incidentId, noteHash)`
- `responseCount(incidentId)`
- `getResponse(incidentId, index)`

## Events

- `IncidentReported` — emitted whenever the matching state change happens.
- `IncidentStatusChanged` — emitted whenever the matching state change happens.
- `IncidentAssigned` — emitted whenever the matching state change happens.
- `ResponseLogged` — emitted whenever the matching state change happens.

## Terms defined

Incident, severity, status, response log, detail hash.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
