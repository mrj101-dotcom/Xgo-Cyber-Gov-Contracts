// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberBreach
/// @author Xgo
/// @notice Breach notification records: scope hash, notification dates and remediation.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberBreach {
    address public owner;
    address public officer;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event OfficerChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberBreach: caller is not owner");
        _;
    }

    modifier onlyOfficer() {
        require(msg.sender == officer || msg.sender == owner, "XgoCyberBreach: caller is not officer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberBreach: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        officer = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberBreach: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the officer role holder.
    function setOfficer(address newOfficer) external onlyOwner {
        require(newOfficer != address(0), "XgoCyberBreach: zero address");
        emit OfficerChanged(officer, newOfficer);
        officer = newOfficer;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberBreach: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberBreach: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum BreachStatus { Reported, Notified, Remediating, Closed }

    struct Breach {
        uint256 id;
        string referenceId;
        string scopeHash;
        uint256 discoveredAt;
        uint256 notifiedAt;
        BreachStatus status;
        string remediationHash;
        address reporter;
        uint256 updatedAt;
    }

    uint256 public breachCount;
    mapping(uint256 => Breach) public breaches;
    mapping(BreachStatus => uint256[]) public breachesByStatus;

    event BreachReported(uint256 indexed breachId, string referenceId, string scopeHash, address indexed reporter);
    event BreachNotified(uint256 indexed breachId, uint256 notifiedAt, address indexed actor);
    event BreachStatusChanged(uint256 indexed breachId, BreachStatus indexed status, address indexed actor);
    event BreachRemediationRecorded(uint256 indexed breachId, string remediationHash, address indexed actor);

    /// @notice Report a breach. Only a scope hash is stored, never affected data.
    function reportBreach(string calldata referenceId, string calldata scopeHash, uint256 discoveredAt) external whenNotPaused returns (uint256) {
        require(bytes(referenceId).length > 0, "XgoCyberBreach: empty reference");
        require(bytes(scopeHash).length > 0, "XgoCyberBreach: empty scope hash");
        require(discoveredAt <= block.timestamp, "XgoCyberBreach: discovered date in future");
        breachCount += 1;
        uint256 id = breachCount;
        breaches[id] = Breach(id, referenceId, scopeHash, discoveredAt, 0, BreachStatus.Reported, "", msg.sender, block.timestamp);
        breachesByStatus[BreachStatus.Reported].push(id);
        emit BreachReported(id, referenceId, scopeHash, msg.sender);
        return id;
    }

    /// @notice Record that affected parties / regulators were notified.
    function recordNotification(uint256 breachId) external onlyOfficer whenNotPaused {
        require(breachId > 0 && breachId <= breachCount, "XgoCyberBreach: unknown breach");
        require(breaches[breachId].status == BreachStatus.Reported, "XgoCyberBreach: not in Reported status");
        breaches[breachId].notifiedAt = block.timestamp;
        breaches[breachId].status = BreachStatus.Notified;
        breaches[breachId].updatedAt = block.timestamp;
        emit BreachNotified(breachId, block.timestamp, msg.sender);
    }

    /// @notice Move a breach through remediation to closure.
    function updateStatus(uint256 breachId, BreachStatus newStatus) external onlyOfficer whenNotPaused {
        require(breachId > 0 && breachId <= breachCount, "XgoCyberBreach: unknown breach");
        require(breaches[breachId].status != BreachStatus.Closed, "XgoCyberBreach: already closed");
        breaches[breachId].status = newStatus;
        breaches[breachId].updatedAt = block.timestamp;
        breachesByStatus[newStatus].push(breachId);
        emit BreachStatusChanged(breachId, newStatus, msg.sender);
    }

    /// @notice Record remediation (hash of the remediation record only).
    function recordRemediation(uint256 breachId, string calldata remediationHash) external onlyOfficer whenNotPaused {
        require(breachId > 0 && breachId <= breachCount, "XgoCyberBreach: unknown breach");
        require(bytes(remediationHash).length > 0, "XgoCyberBreach: empty remediation hash");
        breaches[breachId].remediationHash = remediationHash;
        breaches[breachId].status = BreachStatus.Remediating;
        breaches[breachId].updatedAt = block.timestamp;
        emit BreachRemediationRecorded(breachId, remediationHash, msg.sender);
    }
}
