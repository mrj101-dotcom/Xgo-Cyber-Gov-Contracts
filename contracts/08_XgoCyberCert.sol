// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberCert
/// @author Xgo
/// @notice Security certifications: issuer, scope, expiry and revocation.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberCert {
    address public owner;
    address public issuer;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event IssuerChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberCert: caller is not owner");
        _;
    }

    modifier onlyIssuer() {
        require(msg.sender == issuer || msg.sender == owner, "XgoCyberCert: caller is not issuer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberCert: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        issuer = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberCert: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the issuer role holder.
    function setIssuer(address newIssuer) external onlyOwner {
        require(newIssuer != address(0), "XgoCyberCert: zero address");
        emit IssuerChanged(issuer, newIssuer);
        issuer = newIssuer;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberCert: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberCert: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum CertStatus { Active, Expired, Revoked }

    struct Certificate {
        uint256 id;
        string certId;
        string scopeHash;
        address holder;
        uint256 issuedAt;
        uint256 expiresAt;
        CertStatus status;
    }

    uint256 public certCount;
    mapping(uint256 => Certificate) public certificates;
    mapping(string => uint256) public certIdByRef;
    mapping(address => uint256[]) public certsByHolder;

    event CertificateIssued(uint256 indexed certId, string referenceId, address indexed holder, uint256 expiresAt);
    event CertificateRenewed(uint256 indexed certId, uint256 newExpiresAt);
    event CertificateRevoked(uint256 indexed certId, address indexed actor);

    /// @notice Issue a certificate to a holder, expiring on a set date.
    function issueCertificate(string calldata certId, string calldata scopeHash, address holder, uint256 expiresAt) external onlyIssuer whenNotPaused returns (uint256) {
        require(bytes(certId).length > 0, "XgoCyberCert: empty reference");
        require(certIdByRef[certId] == 0, "XgoCyberCert: already issued");
        require(holder != address(0), "XgoCyberCert: zero address");
        require(expiresAt > block.timestamp, "XgoCyberCert: expiry must be in future");
        certCount += 1;
        uint256 id = certCount;
        certificates[id] = Certificate(id, certId, scopeHash, holder, block.timestamp, expiresAt, CertStatus.Active);
        certIdByRef[certId] = id;
        certsByHolder[holder].push(id);
        emit CertificateIssued(id, certId, holder, expiresAt);
        return id;
    }

    /// @notice Renew a certificate to a later expiry.
    function renewCertificate(uint256 certId, uint256 newExpiresAt) external onlyIssuer whenNotPaused {
        require(certId > 0 && certId <= certCount, "XgoCyberCert: unknown certificate");
        require(certificates[certId].status == CertStatus.Active, "XgoCyberCert: not active");
        require(newExpiresAt > block.timestamp, "XgoCyberCert: expiry must be in future");
        certificates[certId].expiresAt = newExpiresAt;
        emit CertificateRenewed(certId, newExpiresAt);
    }

    /// @notice Revoke a certificate.
    function revokeCertificate(uint256 certId) external onlyIssuer whenNotPaused {
        require(certId > 0 && certId <= certCount, "XgoCyberCert: unknown certificate");
        require(certificates[certId].status == CertStatus.Active, "XgoCyberCert: not active");
        certificates[certId].status = CertStatus.Revoked;
        emit CertificateRevoked(certId, msg.sender);
    }

    /// @notice Is a certificate currently valid (active and unexpired)?
    function isValid(uint256 certId) external view returns (bool) {
        if (certId == 0 || certId > certCount) return false;
        Certificate memory c = certificates[certId];
        return c.status == CertStatus.Active && c.expiresAt > block.timestamp;
    }
}
