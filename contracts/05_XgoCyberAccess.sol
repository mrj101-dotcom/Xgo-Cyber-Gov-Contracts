// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberAccess
/// @author Xgo
/// @notice Access control registry: roles and permissions for government systems.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberAccess {
    address public owner;
    address public admin;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AdminChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberAccess: caller is not owner");
        _;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin || msg.sender == owner, "XgoCyberAccess: caller is not admin");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberAccess: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        admin = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberAccess: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the admin role holder.
    function setAdmin(address newAdmin) external onlyOwner {
        require(newAdmin != address(0), "XgoCyberAccess: zero address");
        emit AdminChanged(admin, newAdmin);
        admin = newAdmin;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberAccess: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberAccess: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum Role { None, Viewer, Operator, Approver, SystemAdmin }

    struct Grant {
        address user;
        string systemId;
        Role role;
        uint256 expiresAt;
        bool active;
        address grantedBy;
        uint256 grantedAt;
    }

    uint256 public grantCount;
    mapping(uint256 => Grant) public grants;
    mapping(address => mapping(string => uint256)) public grantIdByUserSystem;
    mapping(string => uint256[]) public grantsBySystem;

    event AccessGranted(uint256 indexed grantId, address indexed user, string systemId, Role indexed role);
    event AccessRevoked(uint256 indexed grantId, address indexed user, string systemId, address indexed actor);
    event AccessRenewed(uint256 indexed grantId, uint256 newExpiresAt);

    /// @notice Grant a role to a user for one system, with an expiry.
    function grantAccess(address user, string calldata systemId, Role role, uint256 expiresAt) external onlyAdmin whenNotPaused returns (uint256) {
        require(user != address(0), "XgoCyberAccess: zero address");
        require(bytes(systemId).length > 0, "XgoCyberAccess: empty system");
        require(role != Role.None, "XgoCyberAccess: role is None");
        require(expiresAt > block.timestamp, "XgoCyberAccess: expiry must be in future");
        grantCount += 1;
        uint256 id = grantCount;
        grants[id] = Grant(user, systemId, role, expiresAt, true, msg.sender, block.timestamp);
        grantIdByUserSystem[user][systemId] = id;
        grantsBySystem[systemId].push(id);
        emit AccessGranted(id, user, systemId, role);
        return id;
    }

    /// @notice Revoke a grant immediately.
    function revokeAccess(uint256 grantId) external onlyAdmin whenNotPaused {
        require(grantId > 0 && grantId <= grantCount, "XgoCyberAccess: unknown grant");
        require(grants[grantId].active, "XgoCyberAccess: already inactive");
        grants[grantId].active = false;
        emit AccessRevoked(grantId, grants[grantId].user, grants[grantId].systemId, msg.sender);
    }

    /// @notice Extend a grant's expiry.
    function renewAccess(uint256 grantId, uint256 newExpiresAt) external onlyAdmin whenNotPaused {
        require(grantId > 0 && grantId <= grantCount, "XgoCyberAccess: unknown grant");
        require(grants[grantId].active, "XgoCyberAccess: inactive");
        require(newExpiresAt > block.timestamp, "XgoCyberAccess: expiry must be in future");
        grants[grantId].expiresAt = newExpiresAt;
        emit AccessRenewed(grantId, newExpiresAt);
    }

    /// @notice Is a user currently authorised for a system at a given role or above?
    function isAuthorized(address user, string calldata systemId, Role minimumRole) external view returns (bool) {
        uint256 id = grantIdByUserSystem[user][systemId];
        if (id == 0) return false;
        Grant memory g = grants[id];
        return g.active && g.expiresAt > block.timestamp && uint8(g.role) >= uint8(minimumRole);
    }
}
