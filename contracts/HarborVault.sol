// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title HarborVault
/// @notice Holds an owner's funds on Harborline and lets the owner's AI trading
///         agent ("Tern") move USDC to approved venues within per-action and
///         daily limits. ETH can be deposited and withdrawn by depositors.
contract HarborVault {
    address public owner;
    address public agent;
    IERC20 public immutable usdc;

    uint256 public perActionLimit; // USDC base units (6 decimals)
    uint256 public dailyLimit;     // USDC base units (6 decimals)
    uint256 public spentToday;
    uint256 public dayStart;

    mapping(address => bool) public allowedVenues;
    mapping(address => uint256) public ethCredit;

    event AgentSet(address indexed agent);
    event LimitsUpdated(uint256 perActionLimit, uint256 dailyLimit);
    event VenueSet(address indexed venue, bool allowed);
    event AgentTransfer(address indexed to, uint256 amount);
    event VenueApproved(address indexed venue);
    event EthDeposited(address indexed from, uint256 amount);
    event EthWithdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier onlyAgent() {
        require(msg.sender == agent, "not agent");
        _;
    }

    constructor(address _usdc, uint256 _perActionLimit, uint256 _dailyLimit) {
        owner = msg.sender;
        usdc = IERC20(_usdc);
        perActionLimit = _perActionLimit;
        dailyLimit = _dailyLimit;
        dayStart = block.timestamp;
    }

    receive() external payable {
        ethCredit[msg.sender] += msg.value;
        emit EthDeposited(msg.sender, msg.value);
    }

    // ----- Owner configuration -----

    function setAgent(address _agent) external {
        require(tx.origin == owner, "not owner");
        agent = _agent;
        emit AgentSet(_agent);
    }

    function setPerActionLimit(uint256 _perActionLimit) external onlyOwner {
        perActionLimit = _perActionLimit;
        emit LimitsUpdated(_perActionLimit, dailyLimit);
    }

    function setDailyLimit(uint256 _dailyLimit) external {
        dailyLimit = _dailyLimit;
        emit LimitsUpdated(perActionLimit, _dailyLimit);
    }

    function setVenue(address venue, bool allowed) external onlyOwner {
        allowedVenues[venue] = allowed;
        emit VenueSet(venue, allowed);
    }

    // ----- Agent actions -----

    function agentTransfer(address to, uint256 amount) external onlyAgent {
        require(allowedVenues[to], "venue not allowed");
        require(amount <= perActionLimit, "over per-action limit");

        if (block.timestamp >= dayStart + 1 days) {
            dayStart = block.timestamp;
            spentToday = 0;
        }
        require(amount <= dailyLimit, "over daily limit");
        spentToday += amount;

        require(usdc.transfer(to, amount), "transfer failed");
        emit AgentTransfer(to, amount);
    }

    function approveVenue(address venue) external onlyAgent {
        require(allowedVenues[venue], "venue not allowed");
        usdc.approve(venue, type(uint256).max);
        emit VenueApproved(venue);
    }

    // ----- ETH deposits -----

    function depositEth() external payable {
        ethCredit[msg.sender] += msg.value;
        emit EthDeposited(msg.sender, msg.value);
    }

    function withdrawAllEth() external {
        uint256 amount = ethCredit[msg.sender];
        require(amount > 0, "nothing to withdraw");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "send failed");
        ethCredit[msg.sender] = 0;
        emit EthWithdrawn(msg.sender, amount);
    }
}
