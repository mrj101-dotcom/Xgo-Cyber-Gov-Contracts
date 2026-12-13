// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberThreatIntel
/// @author Xgo
/// @notice Threat intelligence records: indicator hashes, severity, source and expiry.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberThreatIntel {
    address public owner;
    address public analyst;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AnalystChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberThreatIntel: caller is not owner");
        _;
    }

    modifier onlyAnalyst() {
        require(msg.sender == analyst || msg.sender == owner, "XgoCyberThreatIntel: caller is not analyst");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberThreatIntel: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        analyst = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberThreatIntel: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the analyst role holder.
    function setAnalyst(address newAnalyst) external onlyOwner {
        require(newAnalyst != address(0), "XgoCyberThreatIntel: zero address");
        emit AnalystChanged(analyst, newAnalyst);
        analyst = newAnalyst;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberThreatIntel: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberThreatIntel: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum IndicatorType { IP, Domain, FileHash, URL, Other }
    enum Severity { Low, Medium, High, Critical }

    struct Indicator {
        uint256 id;
        IndicatorType indicatorType;
        string indicatorHash;
        Severity severity;
        string sourceId;
        uint256 expiresAt;
        bool active;
        address addedBy;
        uint256 addedAt;
    }

    uint256 public indicatorCount;
    mapping(uint256 => Indicator) public indicators;
    mapping(string => uint256) public indicatorIdByHash;
    mapping(IndicatorType => uint256[]) public indicatorsByType;

    event IndicatorAdded(uint256 indexed indicatorId, IndicatorType indexed indicatorType, string indicatorHash, Severity severity);
    event IndicatorRevoked(uint256 indexed indicatorId, address indexed actor);
    event IndicatorRenewed(uint256 indexed indicatorId, uint256 newExpiresAt);

    /// @notice Add a threat indicator. Only its hash is stored, never the raw indicator value.
    function addIndicator(IndicatorType indicatorType, string calldata indicatorHash, Severity severity, string calldata sourceId, uint256 expiresAt) external onlyAnalyst whenNotPaused returns (uint256) {
        require(bytes(indicatorHash).length > 0, "XgoCyberThreatIntel: empty hash");
        require(expiresAt > block.timestamp, "XgoCyberThreatIntel: expiry must be in future");
        require(indicatorIdByHash[indicatorHash] == 0, "XgoCyberThreatIntel: already recorded");
        indicatorCount += 1;
        uint256 id = indicatorCount;
        indicators[id] = Indicator(id, indicatorType, indicatorHash, severity, sourceId, expiresAt, true, msg.sender, block.timestamp);
        indicatorIdByHash[indicatorHash] = id;
        indicatorsByType[indicatorType].push(id);
        emit IndicatorAdded(id, indicatorType, indicatorHash, severity);
        return id;
    }

    /// @notice Revoke (deactivate) an indicator, e.g. a false positive.
    function revokeIndicator(uint256 indicatorId) external onlyAnalyst whenNotPaused {
        require(indicatorId > 0 && indicatorId <= indicatorCount, "XgoCyberThreatIntel: unknown indicator");
        require(indicators[indicatorId].active, "XgoCyberThreatIntel: already inactive");
        indicators[indicatorId].active = false;
        emit IndicatorRevoked(indicatorId, msg.sender);
    }

    /// @notice Extend an indicator's expiry.
    function renewIndicator(uint256 indicatorId, uint256 newExpiresAt) external onlyAnalyst whenNotPaused {
        require(indicatorId > 0 && indicatorId <= indicatorCount, "XgoCyberThreatIntel: unknown indicator");
        require(indicators[indicatorId].active, "XgoCyberThreatIntel: inactive");
        require(newExpiresAt > block.timestamp, "XgoCyberThreatIntel: expiry must be in future");
        indicators[indicatorId].expiresAt = newExpiresAt;
        emit IndicatorRenewed(indicatorId, newExpiresAt);
    }

    /// @notice Is an indicator currently active and unexpired?
    function isActive(uint256 indicatorId) external view returns (bool) {
        if (indicatorId == 0 || indicatorId > indicatorCount) return false;
        Indicator memory ind = indicators[indicatorId];
        return ind.active && ind.expiresAt > block.timestamp;
    }
}
