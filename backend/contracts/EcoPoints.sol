// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract EcoPoints {
    address public owner;
    mapping(address => uint256) public points;

    event PointsAdded(address indexed user, uint256 amount, uint256 timestamp);
    event PointsRedeemed(address indexed user, uint256 amount, uint256 timestamp);

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function addPoints(address user, uint256 amount) external onlyOwner {
        points[user] += amount;
        emit PointsAdded(user, amount, block.timestamp);
    }

    function redeemPoints(address user, uint256 amount) external onlyOwner {
        require(points[user] >= amount, "insufficient points");
        points[user] -= amount;
        emit PointsRedeemed(user, amount, block.timestamp);
    }

    function getPoints(address user) external view returns (uint256) {
        return points[user];
    }
}
