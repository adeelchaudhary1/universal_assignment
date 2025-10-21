// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {StdUtils} from "./StdUtils.sol";
import {Vm} from "./Vm.sol";

abstract contract StdCheats {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function bound(uint256 x, uint256 min, uint256 max) internal pure returns (uint256) {
        return StdUtils.bound(x, min, max);
    }

    function makeAddr(string memory name) internal returns (address addr) {
        addr = address(uint160(uint256(keccak256(abi.encodePacked(name)))));
        vm.label(addr, name);
    }
}
