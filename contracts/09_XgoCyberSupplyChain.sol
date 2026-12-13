// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberSupplyChain
/// @author Xgo
/// @notice Supply chain security: vendors, component hashes, risk and approval.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberSupplyChain {
    address public owner;
    address public assessor;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AssessorChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberSupplyChain: caller is not owner");
        _;
    }

    modifier onlyAssessor() {
        require(msg.sender == assessor || msg.sender == owner, "XgoCyberSupplyChain: caller is not assessor");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberSupplyChain: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        assessor = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberSupplyChain: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the assessor role holder.
    function setAssessor(address newAssessor) external onlyOwner {
        require(newAssessor != address(0), "XgoCyberSupplyChain: zero address");
        emit AssessorChanged(assessor, newAssessor);
        assessor = newAssessor;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberSupplyChain: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberSupplyChain: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum RiskLevel { Low, Medium, High, Critical }
    enum ApprovalStatus { Pending, Approved, Rejected }

    struct Component {
        uint256 id;
        string vendorId;
        string componentHash;
        RiskLevel risk;
        ApprovalStatus approval;
        address registeredBy;
        uint256 registeredAt;
        uint256 updatedAt;
    }

    uint256 public componentCount;
    mapping(uint256 => Component) public components;
    mapping(string => uint256) public componentIdByHash;
    mapping(string => uint256[]) public componentsByVendor;

    event ComponentRegistered(uint256 indexed componentId, string vendorId, string componentHash, RiskLevel risk);
    event ComponentApproved(uint256 indexed componentId, address indexed actor);
    event ComponentRejected(uint256 indexed componentId, address indexed actor);
    event RiskUpdated(uint256 indexed componentId, RiskLevel indexed risk, address indexed actor);

    /// @notice Register a vendor component by its hash (never the component itself).
    function registerComponent(string calldata vendorId, string calldata componentHash, RiskLevel risk) external whenNotPaused returns (uint256) {
        require(bytes(vendorId).length > 0, "XgoCyberSupplyChain: empty vendor");
        require(bytes(componentHash).length > 0, "XgoCyberSupplyChain: empty hash");
        require(componentIdByHash[componentHash] == 0, "XgoCyberSupplyChain: already registered");
        componentCount += 1;
        uint256 id = componentCount;
        components[id] = Component(id, vendorId, componentHash, risk, ApprovalStatus.Pending, msg.sender, block.timestamp, block.timestamp);
        componentIdByHash[componentHash] = id;
        componentsByVendor[vendorId].push(id);
        emit ComponentRegistered(id, vendorId, componentHash, risk);
        return id;
    }

    /// @notice Approve a component for use.
    function approveComponent(uint256 componentId) external onlyAssessor whenNotPaused {
        require(componentId > 0 && componentId <= componentCount, "XgoCyberSupplyChain: unknown component");
        require(components[componentId].approval == ApprovalStatus.Pending, "XgoCyberSupplyChain: already decided");
        components[componentId].approval = ApprovalStatus.Approved;
        components[componentId].updatedAt = block.timestamp;
        emit ComponentApproved(componentId, msg.sender);
    }

    /// @notice Reject a component.
    function rejectComponent(uint256 componentId) external onlyAssessor whenNotPaused {
        require(componentId > 0 && componentId <= componentCount, "XgoCyberSupplyChain: unknown component");
        require(components[componentId].approval == ApprovalStatus.Pending, "XgoCyberSupplyChain: already decided");
        components[componentId].approval = ApprovalStatus.Rejected;
        components[componentId].updatedAt = block.timestamp;
        emit ComponentRejected(componentId, msg.sender);
    }

    /// @notice Update a component's assessed risk level.
    function updateRisk(uint256 componentId, RiskLevel risk) external onlyAssessor whenNotPaused {
        require(componentId > 0 && componentId <= componentCount, "XgoCyberSupplyChain: unknown component");
        components[componentId].risk = risk;
        components[componentId].updatedAt = block.timestamp;
        emit RiskUpdated(componentId, risk, msg.sender);
    }
}
