# XgoCyberCert

- **Contract:** `XgoCyberCert`
- **File:** `contracts/08_XgoCyberCert.sol`
- **Role:** Issuer
- **Purpose (plain English):** Security certifications: issuer, scope, expiry, revocation

## What it does

Security certifications: issuer, scope, expiry, revocation. It is part of the Xgo Cyber Security Government suite, which is
defensive and protective only: it records and tracks cyber security work for
government systems. It holds no real funds, stores no personal data on-chain
(only hashes, opaque reference IDs and addresses), and connects to no live
threat feed or real network.

## Key functions

- `issueCertificate(certId, scopeHash, holder, expiresAt)`
- `renewCertificate(certId, newExpiresAt)`
- `revokeCertificate(certId)`
- `isValid(certId)`

## Events

- `CertificateIssued` — emitted whenever the matching state change happens.
- `CertificateRenewed` — emitted whenever the matching state change happens.
- `CertificateRevoked` — emitted whenever the matching state change happens.

## Terms defined

Certificate, issuer, scope hash, holder, expiry, revocation, validity.

## How it links to the other contracts

It works alongside the other contracts in the suite (`XgoCyberIncident`, `XgoCyberThreatIntel`, `XgoCyberVuln`, `XgoCyberAudit`, `XgoCyberAccess`, `XgoCyberCompliance`, `XgoCyberBreach`, `XgoCyberSupplyChain`, `XgoCyberResponse`). For example,
an incident recorded here is answered with a playbook from `XgoCyberResponse`,
a finding from `XgoCyberAudit` may trigger a vulnerability in
`XgoCyberVuln`, and access to the system is controlled by
`XgoCyberAccess`.

## Limits

Unaudited / educational only. Testnet first, no mainnet deployment. No real
funds, no personal data on-chain, no live threat feeds, no real network
monitoring.
