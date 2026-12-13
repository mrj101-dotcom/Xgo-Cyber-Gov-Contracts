© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Cyber Security Government Smart Contracts — Index

Unaudited / educational only. Testnet first. No mainnet deployment.

| # | Contract | File | Lines | Role | Key functions |
|---|----------|------|------:|------|----------------|
| 01 | `XgoCyberIncident` | `contracts/01_XgoCyberIncident.sol` | 152 | Responder | `reportIncident(referenceId, severity, detailHash)`, `assignResponder(incidentId, responder)`, `updateStatus(incidentId, status)` |
| 02 | `XgoCyberThreatIntel` | `contracts/02_XgoCyberThreatIntel.sol` | 131 | Analyst | `addIndicator(type, indicatorHash, severity, sourceId, expiresAt)`, `revokeIndicator(indicatorId)`, `renewIndicator(indicatorId, newExpiresAt)` |
| 03 | `XgoCyberVuln` | `contracts/03_XgoCyberVuln.sol` | 127 | Coordinator | `reportVulnerability(vulnId, severity, detailHash)`, `updateStatus(vulnId, status)`, `recordFix(vulnId, fixHash)` |
| 04 | `XgoCyberAudit` | `contracts/04_XgoCyberAudit.sol` | 152 | Auditor | `startAudit(referenceId, scopeHash)`, `recordFinding(auditId, severity, detailHash)`, `remediateFinding(findingId, remediationHash)` |
| 05 | `XgoCyberAccess` | `contracts/05_XgoCyberAccess.sol` | 130 | Admin | `grantAccess(user, systemId, role, expiresAt)`, `revokeAccess(grantId)`, `renewAccess(grantId, newExpiresAt)` |
| 06 | `XgoCyberCompliance` | `contracts/06_XgoCyberCompliance.sol` | 122 | Officer | `scheduleCheck(standardId, systemId, dueAt)`, `recordCheck(checkId, result, evidenceHash)`, `isOverdue(checkId)` |
| 07 | `XgoCyberBreach` | `contracts/07_XgoCyberBreach.sol` | 135 | Officer | `reportBreach(referenceId, scopeHash, discoveredAt)`, `recordNotification(breachId)`, `updateStatus(breachId, status)` |
| 08 | `XgoCyberCert` | `contracts/08_XgoCyberCert.sol` | 129 | Issuer | `issueCertificate(certId, scopeHash, holder, expiresAt)`, `renewCertificate(certId, newExpiresAt)`, `revokeCertificate(certId)` |
| 09 | `XgoCyberSupplyChain` | `contracts/09_XgoCyberSupplyChain.sol` | 133 | Assessor | `registerComponent(vendorId, componentHash, risk)`, `approveComponent(componentId)`, `rejectComponent(componentId)` |
| 10 | `XgoCyberResponse` | `contracts/10_XgoCyberResponse.sol` | 168 | Commander | `createPlaybook(name, detailHash)`, `setPlaybookStatus(playbookId, status)`, `createAction(incidentId, playbookId, descriptionHash, assignedTo)` |

**Total: 1379 lines across 10 contracts.**

## 01 — `XgoCyberIncident`

- **File:** `contracts/01_XgoCyberIncident.sol`
- **Purpose:** Cyber incident reporting and response log
- **Role:** Responder
- **Functions:**
  - `reportIncident(referenceId, severity, detailHash)`
  - `assignResponder(incidentId, responder)`
  - `updateStatus(incidentId, status)`
  - `logResponse(incidentId, noteHash)`
  - `responseCount(incidentId)`
  - `getResponse(incidentId, index)`
- **Events:** `IncidentReported`, `IncidentStatusChanged`, `IncidentAssigned`, `ResponseLogged`

## 02 — `XgoCyberThreatIntel`

- **File:** `contracts/02_XgoCyberThreatIntel.sol`
- **Purpose:** Threat intelligence records: indicator hashes, severity, source, expiry
- **Role:** Analyst
- **Functions:**
  - `addIndicator(type, indicatorHash, severity, sourceId, expiresAt)`
  - `revokeIndicator(indicatorId)`
  - `renewIndicator(indicatorId, newExpiresAt)`
  - `isActive(indicatorId)`
- **Events:** `IndicatorAdded`, `IndicatorRevoked`, `IndicatorRenewed`

## 03 — `XgoCyberVuln`

- **File:** `contracts/03_XgoCyberVuln.sol`
- **Purpose:** Vulnerability disclosure: responsible disclosure, triage, fix, closure
- **Role:** Coordinator
- **Functions:**
  - `reportVulnerability(vulnId, severity, detailHash)`
  - `updateStatus(vulnId, status)`
  - `recordFix(vulnId, fixHash)`
- **Events:** `VulnerabilityReported`, `VulnerabilityStatusChanged`, `FixRecorded`

## 04 — `XgoCyberAudit`

- **File:** `contracts/04_XgoCyberAudit.sol`
- **Purpose:** Security audit log: audits, findings, remediation, auditor
- **Role:** Auditor
- **Functions:**
  - `startAudit(referenceId, scopeHash)`
  - `recordFinding(auditId, severity, detailHash)`
  - `remediateFinding(findingId, remediationHash)`
  - `completeAudit(auditId)`
  - `findingCountFor(auditId)`
- **Events:** `AuditStarted`, `AuditCompleted`, `FindingRecorded`, `FindingRemediated`

## 05 — `XgoCyberAccess`

- **File:** `contracts/05_XgoCyberAccess.sol`
- **Purpose:** Access control registry: roles and permissions for government systems
- **Role:** Admin
- **Functions:**
  - `grantAccess(user, systemId, role, expiresAt)`
  - `revokeAccess(grantId)`
  - `renewAccess(grantId, newExpiresAt)`
  - `isAuthorized(user, systemId, minimumRole)`
- **Events:** `AccessGranted`, `AccessRevoked`, `AccessRenewed`

## 06 — `XgoCyberCompliance`

- **File:** `contracts/06_XgoCyberCompliance.sol`
- **Purpose:** Compliance: standards, checks, evidence hashes, pass/fail, deadlines
- **Role:** Officer
- **Functions:**
  - `scheduleCheck(standardId, systemId, dueAt)`
  - `recordCheck(checkId, result, evidenceHash)`
  - `isOverdue(checkId)`
- **Events:** `CheckScheduled`, `CheckRecorded`

## 07 — `XgoCyberBreach`

- **File:** `contracts/07_XgoCyberBreach.sol`
- **Purpose:** Breach notification records: scope hash, notification dates, remediation
- **Role:** Officer
- **Functions:**
  - `reportBreach(referenceId, scopeHash, discoveredAt)`
  - `recordNotification(breachId)`
  - `updateStatus(breachId, status)`
  - `recordRemediation(breachId, remediationHash)`
- **Events:** `BreachReported`, `BreachNotified`, `BreachStatusChanged`, `BreachRemediationRecorded`

## 08 — `XgoCyberCert`

- **File:** `contracts/08_XgoCyberCert.sol`
- **Purpose:** Security certifications: issuer, scope, expiry, revocation
- **Role:** Issuer
- **Functions:**
  - `issueCertificate(certId, scopeHash, holder, expiresAt)`
  - `renewCertificate(certId, newExpiresAt)`
  - `revokeCertificate(certId)`
  - `isValid(certId)`
- **Events:** `CertificateIssued`, `CertificateRenewed`, `CertificateRevoked`

## 09 — `XgoCyberSupplyChain`

- **File:** `contracts/09_XgoCyberSupplyChain.sol`
- **Purpose:** Supply chain security: vendors, component hashes, risk, approval
- **Role:** Assessor
- **Functions:**
  - `registerComponent(vendorId, componentHash, risk)`
  - `approveComponent(componentId)`
  - `rejectComponent(componentId)`
  - `updateRisk(componentId, risk)`
- **Events:** `ComponentRegistered`, `ComponentApproved`, `ComponentRejected`, `RiskUpdated`

## 10 — `XgoCyberResponse`

- **File:** `contracts/10_XgoCyberResponse.sol`
- **Purpose:** Incident response: playbooks, team assignments, actions, after-action review
- **Role:** Commander
- **Functions:**
  - `createPlaybook(name, detailHash)`
  - `setPlaybookStatus(playbookId, status)`
  - `createAction(incidentId, playbookId, descriptionHash, assignedTo)`
  - `completeAction(actionId)`
  - `recordReview(incidentId, reviewHash)`
  - `actionCountFor(incidentId)`
- **Events:** `PlaybookCreated`, `PlaybookStatusChanged`, `ActionCreated`, `ActionCompleted`, `ReviewRecorded`

## Dictionary

One file per contract in [`dictionary/`](dictionary/) plus `glossary-a-z.md` and `INDEX.md`.
