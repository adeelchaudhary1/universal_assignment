// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {StdCheats} from "./StdCheats.sol";

/**
 * @dev Very small stand-in for forge-std's Test contract. Implements a handful
 * of assertion helpers and exposes the cheatcode interface.
 */
contract Test is StdCheats {
    event log(string);
    event log_address(address);
    event log_uint(uint256);

    function fail(string memory message) internal pure {
        revert(message);
    }

    function assertTrue(bool condition, string memory message) internal pure {
        if (!condition) revert(message);
    }

    function assertTrue(bool condition) internal pure {
        if (!condition) revert("assert true failed");
    }

    function assertEq(uint256 a, uint256 b, string memory message) internal pure {
        if (a != b) revert(message);
    }

    function assertEq(uint256 a, uint256 b) internal pure {
        if (a != b) revert("assert eq failed");
    }

    function assertEq(address a, address b, string memory message) internal pure {
        if (a != b) revert(message);
    }

    function assertGt(uint256 a, uint256 b, string memory message) internal pure {
        if (a <= b) revert(message);
    }

    function assertGe(uint256 a, uint256 b, string memory message) internal pure {
        if (a < b) revert(message);
    }

    function assertLe(uint256 a, uint256 b, string memory message) internal pure {
        if (a > b) revert(message);
    }

    function assertLt(uint256 a, uint256 b, string memory message) internal pure {
        if (a >= b) revert(message);
    }

    function assertApproxEqAbs(uint256 a, uint256 b, uint256 maxDelta, string memory message)
        internal
        pure
    {
        uint256 delta = a > b ? a - b : b - a;
        if (delta > maxDelta) revert(message);
    }
}
