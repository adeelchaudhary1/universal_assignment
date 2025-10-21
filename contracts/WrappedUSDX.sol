// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "openzeppelin-contracts/token/ERC20/ERC20.sol";
import {Ownable} from "openzeppelin-contracts/access/Ownable.sol";

import {MockUSDC} from "./MockUSDC.sol";

contract WrappedUSDX is ERC20, Ownable {
    MockUSDC public immutable USDC;
    address public bridge;

    event BridgeUpdated(address indexed newBridge);

    constructor(MockUSDC _usdc, address owner_)
        ERC20("Wrapped Universal USD", "wUSDX", 6)
        Ownable(owner_)
    {
        USDC = _usdc;
    }

    modifier onlyBridge() {
        require(msg.sender == bridge, "wUSDX: not bridge");
        _;
    }

    function setBridge(address newBridge) external onlyOwner {
        require(newBridge != address(0), "wUSDX: zero bridge");
        bridge = newBridge;
        emit BridgeUpdated(newBridge);
    }

    function deposit(uint256 amount, address receiver) external returns (uint256) {
        require(receiver != address(0), "wUSDX: zero receiver");
        require(USDC.transferFrom(msg.sender, address(this), amount));
        _mint(receiver, amount);
        return amount;
    }

    function withdraw(uint256 amount, address receiver, address owner_) external returns (uint256) {
        require(receiver != address(0), "wUSDX: zero receiver");
        if (owner_ != msg.sender) {
            uint256 currentAllowance = allowance(owner_, msg.sender);
            require(currentAllowance >= amount, "wUSDX: insufficient allowance");
            if (currentAllowance != type(uint256).max) {
                _approve(owner_, msg.sender, currentAllowance - amount);
            }
        }
        _burn(owner_, amount);
        require(USDC.transfer(receiver, amount));
        return amount;
    }

    function bridgeMint(address to, uint256 amount) external onlyBridge {
        _mint(to, amount);
    }

    function bridgeBurn(address from, uint256 amount) external onlyBridge {
        _burn(from, amount);
    }
}
