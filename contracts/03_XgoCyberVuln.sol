// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberVuln
/// @author Xgo
/// @notice Vulnerability disclosure: responsible disclosure, triage, fix and closure.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberVuln {
    address public owner;
    address public coordinator;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event CoordinatorChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberVuln: caller is not owner");
        _;
    }

    modifier onlyCoordinator() {
        require(msg.sender == coordinator || msg.sender == owner, "XgoCyberVuln: caller is not coordinator");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberVuln: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        coordinator = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberVuln: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the coordinator role holder.
    function setCoordinator(address newCoordinator) external onlyOwner {
        require(newCoordinator != address(0), "XgoCyberVuln: zero address");
        emit CoordinatorChanged(coordinator, newCoordinator);
        coordinator = newCoordinator;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberVuln: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberVuln: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum Severity { Low, Medium, High, Critical }
    enum VulnStatus { Reported, Triaged, Confirmed, Fixed, Closed }

    struct Vulnerability {
        uint256 id;
        string vulnId;
        Severity severity;
        VulnStatus status;
        string detailHash;
        string fixHash;
        address reporter;
        uint256 reportedAt;
        uint256 updatedAt;
    }

    uint256 public vulnCount;
    mapping(uint256 => Vulnerability) public vulnerabilities;
    mapping(string => uint256) public vulnIdByRef;
    mapping(VulnStatus => uint256[]) public vulnsByStatus;

    event VulnerabilityReported(uint256 indexed vulnId, string referenceId, Severity severity, address indexed reporter);
    event VulnerabilityStatusChanged(uint256 indexed vulnId, VulnStatus indexed status, address indexed actor);
    event FixRecorded(uint256 indexed vulnId, string fixHash, address indexed actor);

    /// @notice Report a vulnerability for responsible disclosure. Hashes only.
    function reportVulnerability(string calldata vulnId, Severity severity, string calldata detailHash) external whenNotPaused returns (uint256) {
        require(bytes(vulnId).length > 0, "XgoCyberVuln: empty reference");
        require(vulnIdByRef[vulnId] == 0, "XgoCyberVuln: already reported");
        require(bytes(detailHash).length > 0, "XgoCyberVuln: empty detail hash");
        vulnCount += 1;
        uint256 id = vulnCount;
        vulnerabilities[id] = Vulnerability(id, vulnId, severity, VulnStatus.Reported, detailHash, "", msg.sender, block.timestamp, block.timestamp);
        vulnIdByRef[vulnId] = id;
        vulnsByStatus[VulnStatus.Reported].push(id);
        emit VulnerabilityReported(id, vulnId, severity, msg.sender);
        return id;
    }

    /// @notice Move a vulnerability through triage to closure.
    function updateStatus(uint256 vulnId, VulnStatus newStatus) external onlyCoordinator whenNotPaused {
        require(vulnId > 0 && vulnId <= vulnCount, "XgoCyberVuln: unknown vulnerability");
        require(vulnerabilities[vulnId].status != VulnStatus.Closed, "XgoCyberVuln: already closed");
        vulnerabilities[vulnId].status = newStatus;
        vulnerabilities[vulnId].updatedAt = block.timestamp;
        vulnsByStatus[newStatus].push(vulnId);
        emit VulnerabilityStatusChanged(vulnId, newStatus, msg.sender);
    }

    /// @notice Record the fix (hash of the fix record / patch reference only).
    function recordFix(uint256 vulnId, string calldata fixHash) external onlyCoordinator whenNotPaused {
        require(vulnId > 0 && vulnId <= vulnCount, "XgoCyberVuln: unknown vulnerability");
        require(bytes(fixHash).length > 0, "XgoCyberVuln: empty fix hash");
        vulnerabilities[vulnId].fixHash = fixHash;
        vulnerabilities[vulnId].status = VulnStatus.Fixed;
        vulnerabilities[vulnId].updatedAt = block.timestamp;
        emit FixRecorded(vulnId, fixHash, msg.sender);
    }
}
