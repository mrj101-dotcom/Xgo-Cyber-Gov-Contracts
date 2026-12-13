# XgoCyberResponse

- **Contract:** `XgoCyberResponse`
- **File:** `contracts/10_XgoCyberResponse.sol`
- **Role:** Commander
- **Purpose (plain English):** Incident response: playbooks, team assignments, actions, after-action review

## What it does

Incident response: playbooks, team assignments, actions, after-action review. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `createPlaybook(name, detailHash)`
- `setPlaybookStatus(playbookId, status)`
- `createAction(incidentId, playbookId, descriptionHash, assignedTo)`
- `completeAction(actionId)`
- `recordReview(incidentId, reviewHash)`
- `actionCountFor(incidentId)`

## Events

- `PlaybookCreated` — emitted whenever the matching state change happens.
- `PlaybookStatusChanged` — emitted whenever the matching state change happens.
- `ActionCreated` — emitted whenever the matching state change happens.
- `ActionCompleted` — emitted whenever the matching state change happens.
- `ReviewRecorded` — emitted whenever the matching state change happens.

## Terms defined

Playbook, action, assignee, after-action review, commander.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberCert`, `XgoCyberSupplyChain`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
