// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberIncident
/// @author Xgo
/// @notice Cyber incident reporting and response log for government systems.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberIncident {
    address public owner;
    address public responder;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event ResponderChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberIncident: caller is not owner");
        _;
    }

    modifier onlyResponder() {
        require(msg.sender == responder || msg.sender == owner, "XgoCyberIncident: caller is not responder");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberIncident: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        responder = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberIncident: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the responder role holder.
    function setResponder(address newResponder) external onlyOwner {
        require(newResponder != address(0), "XgoCyberIncident: zero address");
        emit ResponderChanged(responder, newResponder);
        responder = newResponder;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberIncident: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberIncident: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum Severity { Low, Medium, High, Critical }
    enum IncidentStatus { Open, Triaged, Contained, Resolved, Closed }

    struct Incident {
        uint256 id;
        string referenceId;
        Severity severity;
        IncidentStatus status;
        string detailHash;
        address reporter;
        address assignedResponder;
        uint256 reportedAt;
        uint256 updatedAt;
    }

    struct ResponseEntry {
        uint256 incidentId;
        string noteHash;
        address actor;
        uint256 timestamp;
    }

    uint256 public incidentCount;
    mapping(uint256 => Incident) public incidents;
    mapping(uint256 => ResponseEntry[]) public responseLog;
    mapping(IncidentStatus => uint256[]) public incidentsByStatus;

    event IncidentReported(uint256 indexed incidentId, string referenceId, Severity severity, address indexed reporter);
    event IncidentStatusChanged(uint256 indexed incidentId, IncidentStatus indexed status, address indexed actor);
    event IncidentAssigned(uint256 indexed incidentId, address indexed assignedResponder);
    event ResponseLogged(uint256 indexed incidentId, string noteHash, address indexed actor);

    /// @notice Report a new incident. Only the detail hash is stored, never the detail itself.
    function reportIncident(string calldata referenceId, Severity severity, string calldata detailHash) external whenNotPaused returns (uint256) {
        require(bytes(referenceId).length > 0, "XgoCyberIncident: empty reference");
        require(bytes(detailHash).length > 0, "XgoCyberIncident: empty detail hash");
        incidentCount += 1;
        uint256 id = incidentCount;
        incidents[id] = Incident(id, referenceId, severity, IncidentStatus.Open, detailHash, msg.sender, address(0), block.timestamp, block.timestamp);
        incidentsByStatus[IncidentStatus.Open].push(id);
        emit IncidentReported(id, referenceId, severity, msg.sender);
        return id;
    }

    /// @notice Assign a responder to an open incident.
    function assignResponder(uint256 incidentId, address responderAddr) external onlyResponder whenNotPaused {
        require(incidentId > 0 && incidentId <= incidentCount, "XgoCyberIncident: unknown incident");
        require(responderAddr != address(0), "XgoCyberIncident: zero address");
        incidents[incidentId].assignedResponder = responderAddr;
        incidents[incidentId].updatedAt = block.timestamp;
        emit IncidentAssigned(incidentId, responderAddr);
    }

    /// @notice Move an incident to a new status. Closed incidents cannot change.
    function updateStatus(uint256 incidentId, IncidentStatus newStatus) external onlyResponder whenNotPaused {
        require(incidentId > 0 && incidentId <= incidentCount, "XgoCyberIncident: unknown incident");
        require(incidents[incidentId].status != IncidentStatus.Closed, "XgoCyberIncident: already closed");
        incidents[incidentId].status = newStatus;
        incidents[incidentId].updatedAt = block.timestamp;
        incidentsByStatus[newStatus].push(incidentId);
        emit IncidentStatusChanged(incidentId, newStatus, msg.sender);
    }

    /// @notice Append a response-log entry (hash of the off-chain note only).
    function logResponse(uint256 incidentId, string calldata noteHash) external onlyResponder whenNotPaused {
        require(incidentId > 0 && incidentId <= incidentCount, "XgoCyberIncident: unknown incident");
        require(bytes(noteHash).length > 0, "XgoCyberIncident: empty note hash");
        responseLog[incidentId].push(ResponseEntry(incidentId, noteHash, msg.sender, block.timestamp));
        incidents[incidentId].updatedAt = block.timestamp;
        emit ResponseLogged(incidentId, noteHash, msg.sender);
    }

    /// @notice How many response-log entries an incident has.
    function responseCount(uint256 incidentId) external view returns (uint256) {
        return responseLog[incidentId].length;
    }

    /// @notice Read one response-log entry.
    function getResponse(uint256 incidentId, uint256 index) external view returns (ResponseEntry memory) {
        require(index < responseLog[incidentId].length, "XgoCyberIncident: index out of range");
        return responseLog[incidentId][index];
    }
}
