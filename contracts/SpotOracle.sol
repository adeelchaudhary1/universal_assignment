// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "openzeppelin-contracts/access/Ownable.sol";

contract SpotOracle is Ownable {
    uint256 public price; // 1e18 precision
    uint256 public lastUpdated;
    address public relayer;

    event RelayerUpdated(address indexed newRelayer);
    event PriceUpdated(uint256 price, uint256 timestamp);

    constructor(address owner_, uint256 initialPrice)
        Ownable(owner_)
    {
        price = initialPrice;
        lastUpdated = block.timestamp;
    }

    modifier onlyRelayer() {
        require(msg.sender == relayer, "Oracle: not relayer");
        _;
    }

    function setRelayer(address newRelayer) external onlyOwner {
        relayer = newRelayer;
        emit RelayerUpdated(newRelayer);
    }

    function updatePrice(uint256 newPrice, uint256 timestamp) external onlyRelayer {
        require(newPrice > 0, "Oracle: price zero");
        price = newPrice;
        lastUpdated = timestamp;
        emit PriceUpdated(newPrice, timestamp);
    }

    function readPrice() external view returns (uint256, uint256) {
        return (price, lastUpdated);
    }
}
