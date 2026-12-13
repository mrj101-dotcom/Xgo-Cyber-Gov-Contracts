// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberCompliance
/// @author Xgo
/// @notice Compliance: standards, checks, evidence hashes, pass/fail and deadlines.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberCompliance {
    address public owner;
    address public officer;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event OfficerChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberCompliance: caller is not owner");
        _;
    }

    modifier onlyOfficer() {
        require(msg.sender == officer || msg.sender == owner, "XgoCyberCompliance: caller is not officer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberCompliance: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        officer = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberCompliance: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the officer role holder.
    function setOfficer(address newOfficer) external onlyOwner {
        require(newOfficer != address(0), "XgoCyberCompliance: zero address");
        emit OfficerChanged(officer, newOfficer);
        officer = newOfficer;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberCompliance: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberCompliance: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum CheckResult { NotRun, Pass, Fail }

    struct ComplianceCheck {
        uint256 id;
        string standardId;
        string systemId;
        CheckResult result;
        string evidenceHash;
        uint256 dueAt;
        uint256 checkedAt;
        address checkedBy;
    }

    uint256 public checkCount;
    mapping(uint256 => ComplianceCheck) public checks;
    mapping(string => uint256[]) public checksByStandard;
    mapping(string => uint256[]) public checksBySystem;

    event CheckScheduled(uint256 indexed checkId, string standardId, string systemId, uint256 dueAt);
    event CheckRecorded(uint256 indexed checkId, CheckResult indexed result, string evidenceHash, address indexed checkedBy);

    /// @notice Schedule a compliance check against a standard, due by a deadline.
    function scheduleCheck(string calldata standardId, string calldata systemId, uint256 dueAt) external onlyOfficer whenNotPaused returns (uint256) {
        require(bytes(standardId).length > 0, "XgoCyberCompliance: empty standard");
        require(bytes(systemId).length > 0, "XgoCyberCompliance: empty system");
        require(dueAt > block.timestamp, "XgoCyberCompliance: due date must be in future");
        checkCount += 1;
        uint256 id = checkCount;
        checks[id] = ComplianceCheck(id, standardId, systemId, CheckResult.NotRun, "", dueAt, 0, address(0));
        checksByStandard[standardId].push(id);
        checksBySystem[systemId].push(id);
        emit CheckScheduled(id, standardId, systemId, dueAt);
        return id;
    }

    /// @notice Record the outcome of a check with an evidence hash (never the evidence itself).
    function recordCheck(uint256 checkId, CheckResult result, string calldata evidenceHash) external onlyOfficer whenNotPaused {
        require(checkId > 0 && checkId <= checkCount, "XgoCyberCompliance: unknown check");
        require(result != CheckResult.NotRun, "XgoCyberCompliance: result must be Pass or Fail");
        require(bytes(evidenceHash).length > 0, "XgoCyberCompliance: empty evidence hash");
        checks[checkId].result = result;
        checks[checkId].evidenceHash = evidenceHash;
        checks[checkId].checkedAt = block.timestamp;
        checks[checkId].checkedBy = msg.sender;
        emit CheckRecorded(checkId, result, evidenceHash, msg.sender);
    }

    /// @notice Is a check overdue (past due, still not run)?
    function isOverdue(uint256 checkId) external view returns (bool) {
        if (checkId == 0 || checkId > checkCount) return false;
        return checks[checkId].result == CheckResult.NotRun && checks[checkId].dueAt < block.timestamp;
    }
}
