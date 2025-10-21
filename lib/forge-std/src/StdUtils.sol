// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

library StdUtils {
    function bound(uint256 x, uint256 min, uint256 max) internal pure returns (uint256 result) {
        require(min <= max, "StdUtils: invalid bounds");
        if (x < min) return min;
        if (x > max) return max;
        return x;
    }
}
