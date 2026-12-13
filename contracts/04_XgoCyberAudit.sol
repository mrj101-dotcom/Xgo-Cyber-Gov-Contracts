// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberAudit
/// @author Xgo
/// @notice Security audit log: audits, findings, remediation and auditor record.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberAudit {
    address public owner;
    address public auditor;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AuditorChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberAudit: caller is not owner");
        _;
    }

    modifier onlyAuditor() {
        require(msg.sender == auditor || msg.sender == owner, "XgoCyberAudit: caller is not auditor");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberAudit: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        auditor = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberAudit: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the auditor role holder.
    function setAuditor(address newAuditor) external onlyOwner {
        require(newAuditor != address(0), "XgoCyberAudit: zero address");
        emit AuditorChanged(auditor, newAuditor);
        auditor = newAuditor;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberAudit: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberAudit: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum AuditStatus { Planned, InProgress, Completed }
    enum FindingSeverity { Low, Medium, High, Critical }
    enum FindingStatus { Open, Remediated, Accepted }

    struct Audit {
        uint256 id;
        string referenceId;
        string scopeHash;
        address auditorAddr;
        AuditStatus status;
        uint256 startedAt;
        uint256 completedAt;
    }

    struct Finding {
        uint256 id;
        uint256 auditId;
        FindingSeverity severity;
        FindingStatus status;
        string detailHash;
        string remediationHash;
        uint256 recordedAt;
    }

    uint256 public auditCount;
    uint256 public findingCount;
    mapping(uint256 => Audit) public audits;
    mapping(uint256 => Finding) public findings;
    mapping(uint256 => uint256[]) public findingsByAudit;

    event AuditStarted(uint256 indexed auditId, string referenceId, string scopeHash, address indexed auditorAddr);
    event AuditCompleted(uint256 indexed auditId, address indexed actor);
    event FindingRecorded(uint256 indexed findingId, uint256 indexed auditId, FindingSeverity severity);
    event FindingRemediated(uint256 indexed findingId, string remediationHash, address indexed actor);

    /// @notice Start a new audit with a scope hash (never the scope contents).
    function startAudit(string calldata referenceId, string calldata scopeHash) external onlyAuditor whenNotPaused returns (uint256) {
        require(bytes(referenceId).length > 0, "XgoCyberAudit: empty reference");
        require(bytes(scopeHash).length > 0, "XgoCyberAudit: empty scope hash");
        auditCount += 1;
        uint256 id = auditCount;
        audits[id] = Audit(id, referenceId, scopeHash, msg.sender, AuditStatus.InProgress, block.timestamp, 0);
        emit AuditStarted(id, referenceId, scopeHash, msg.sender);
        return id;
    }

    /// @notice Record a finding against an in-progress audit.
    function recordFinding(uint256 auditId, FindingSeverity severity, string calldata detailHash) external onlyAuditor whenNotPaused returns (uint256) {
        require(auditId > 0 && auditId <= auditCount, "XgoCyberAudit: unknown audit");
        require(audits[auditId].status == AuditStatus.InProgress, "XgoCyberAudit: audit not in progress");
        require(bytes(detailHash).length > 0, "XgoCyberAudit: empty detail hash");
        findingCount += 1;
        uint256 id = findingCount;
        findings[id] = Finding(id, auditId, severity, FindingStatus.Open, detailHash, "", block.timestamp);
        findingsByAudit[auditId].push(id);
        emit FindingRecorded(id, auditId, severity);
        return id;
    }

    /// @notice Mark a finding remediated with a remediation-record hash.
    function remediateFinding(uint256 findingId, string calldata remediationHash) external onlyAuditor whenNotPaused {
        require(findingId > 0 && findingId <= findingCount, "XgoCyberAudit: unknown finding");
        require(findings[findingId].status == FindingStatus.Open, "XgoCyberAudit: finding not open");
        require(bytes(remediationHash).length > 0, "XgoCyberAudit: empty remediation hash");
        findings[findingId].status = FindingStatus.Remediated;
        findings[findingId].remediationHash = remediationHash;
        emit FindingRemediated(findingId, remediationHash, msg.sender);
    }

    /// @notice Complete an audit. Open findings remain on the record.
    function completeAudit(uint256 auditId) external onlyAuditor whenNotPaused {
        require(auditId > 0 && auditId <= auditCount, "XgoCyberAudit: unknown audit");
        require(audits[auditId].status == AuditStatus.InProgress, "XgoCyberAudit: audit not in progress");
        audits[auditId].status = AuditStatus.Completed;
        audits[auditId].completedAt = block.timestamp;
        emit AuditCompleted(auditId, msg.sender);
    }

    /// @notice How many findings an audit has.
    function findingCountFor(uint256 auditId) external view returns (uint256) {
        return findingsByAudit[auditId].length;
    }
}
