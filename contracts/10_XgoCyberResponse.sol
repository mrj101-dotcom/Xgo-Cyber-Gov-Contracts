// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoCyberResponse
/// @author Xgo
/// @notice Incident response: playbooks, team assignments, actions and after-action review.
/// @dev Defensive / protective only. Educational / unaudited demo only.
///      No offensive hacking, no weapons, no targeting, no surveillance
///      of people, no exploit code. No real funds, no deployment.
///      Only hashes, opaque IDs and addresses are stored on-chain;
///      no personal data, no live threat feeds, no real network data.
contract XgoCyberResponse {
    address public owner;
    address public commander;
    bool public paused;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event CommanderChanged(address indexed previous, address indexed current);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoCyberResponse: caller is not owner");
        _;
    }

    modifier onlyCommander() {
        require(msg.sender == commander || msg.sender == owner, "XgoCyberResponse: caller is not commander");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoCyberResponse: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        commander = msg.sender;
    }

    /// @notice Transfer contract ownership to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoCyberResponse: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Change the commander role holder.
    function setCommander(address newCommander) external onlyOwner {
        require(newCommander != address(0), "XgoCyberResponse: zero address");
        emit CommanderChanged(commander, newCommander);
        commander = newCommander;
    }

    /// @notice Pause new state-changing activity (reads stay open).
    function pause() external onlyOwner {
        require(!paused, "XgoCyberResponse: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Resume state-changing activity.
    function unpause() external onlyOwner {
        require(paused, "XgoCyberResponse: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    enum PlaybookStatus { Draft, Active, Retired }
    enum ActionStatus { Open, Done }

    struct Playbook {
        uint256 id;
        string name;
        string detailHash;
        PlaybookStatus status;
        uint256 createdAt;
    }

    struct Action {
        uint256 id;
        uint256 incidentId;
        uint256 playbookId;
        string descriptionHash;
        address assignedTo;
        ActionStatus status;
        uint256 createdAt;
        uint256 completedAt;
    }

    struct Review {
        uint256 incidentId;
        string reviewHash;
        address reviewer;
        uint256 recordedAt;
    }

    uint256 public playbookCount;
    uint256 public actionCount;
    mapping(uint256 => Playbook) public playbooks;
    mapping(uint256 => Action) public actions;
    mapping(uint256 => uint256[]) public actionsByIncident;
    mapping(uint256 => Review) public reviews;
    mapping(uint256 => bool) public hasReview;

    event PlaybookCreated(uint256 indexed playbookId, string name, string detailHash);
    event PlaybookStatusChanged(uint256 indexed playbookId, PlaybookStatus indexed status, address indexed actor);
    event ActionCreated(uint256 indexed actionId, uint256 indexed incidentId, uint256 indexed playbookId, address assignedTo);
    event ActionCompleted(uint256 indexed actionId, address indexed actor);
    event ReviewRecorded(uint256 indexed incidentId, string reviewHash, address indexed reviewer);

    /// @notice Create a response playbook (hash of the playbook document only).
    function createPlaybook(string calldata name, string calldata detailHash) external onlyCommander whenNotPaused returns (uint256) {
        require(bytes(name).length > 0, "XgoCyberResponse: empty name");
        require(bytes(detailHash).length > 0, "XgoCyberResponse: empty detail hash");
        playbookCount += 1;
        uint256 id = playbookCount;
        playbooks[id] = Playbook(id, name, detailHash, PlaybookStatus.Draft, block.timestamp);
        emit PlaybookCreated(id, name, detailHash);
        return id;
    }

    /// @notice Activate or retire a playbook.
    function setPlaybookStatus(uint256 playbookId, PlaybookStatus newStatus) external onlyCommander whenNotPaused {
        require(playbookId > 0 && playbookId <= playbookCount, "XgoCyberResponse: unknown playbook");
        playbooks[playbookId].status = newStatus;
        emit PlaybookStatusChanged(playbookId, newStatus, msg.sender);
    }

    /// @notice Create a response action for an incident, assigned to a team member.
    function createAction(uint256 incidentId, uint256 playbookId, string calldata descriptionHash, address assignedTo) external onlyCommander whenNotPaused returns (uint256) {
        require(playbookId > 0 && playbookId <= playbookCount, "XgoCyberResponse: unknown playbook");
        require(playbooks[playbookId].status == PlaybookStatus.Active, "XgoCyberResponse: playbook not active");
        require(assignedTo != address(0), "XgoCyberResponse: zero address");
        require(bytes(descriptionHash).length > 0, "XgoCyberResponse: empty description hash");
        actionCount += 1;
        uint256 id = actionCount;
        actions[id] = Action(id, incidentId, playbookId, descriptionHash, assignedTo, ActionStatus.Open, block.timestamp, 0);
        actionsByIncident[incidentId].push(id);
        emit ActionCreated(id, incidentId, playbookId, assignedTo);
        return id;
    }

    /// @notice Mark an action done (assignee or commander).
    function completeAction(uint256 actionId) external whenNotPaused {
        require(actionId > 0 && actionId <= actionCount, "XgoCyberResponse: unknown action");
        require(actions[actionId].status == ActionStatus.Open, "XgoCyberResponse: action not open");
        require(msg.sender == actions[actionId].assignedTo || msg.sender == commander || msg.sender == owner, "XgoCyberResponse: not authorised");
        actions[actionId].status = ActionStatus.Done;
        actions[actionId].completedAt = block.timestamp;
        emit ActionCompleted(actionId, msg.sender);
    }

    /// @notice Record an after-action review (hash of the review only, one per incident).
    function recordReview(uint256 incidentId, string calldata reviewHash) external onlyCommander whenNotPaused {
        require(bytes(reviewHash).length > 0, "XgoCyberResponse: empty review hash");
        require(!hasReview[incidentId], "XgoCyberResponse: review already recorded");
        reviews[incidentId] = Review(incidentId, reviewHash, msg.sender, block.timestamp);
        hasReview[incidentId] = true;
        emit ReviewRecorded(incidentId, reviewHash, msg.sender);
    }

    /// @notice How many actions an incident has.
    function actionCountFor(uint256 incidentId) external view returns (uint256) {
        return actionsByIncident[incidentId].length;
    }
}
