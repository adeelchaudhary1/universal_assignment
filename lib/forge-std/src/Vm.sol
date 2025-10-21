// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @dev Cheatcode interface exposed by the Foundry runtime.
 * This is a trimmed version that includes the calls used in the assignment tests.
 */
interface Vm {
    // Prank / signer manipulation
    function prank(address) external;
    function startPrank(address) external;
    function startPrank(address, address) external;
    function stopPrank() external;

    // Environment editing
    function warp(uint256) external;
    function roll(uint256) external;
    function deal(address account, uint256 newBalance) external;

    // Expectation helpers
    function expectRevert(bytes calldata) external;
    function expectRevert(bytes4) external;
    function expectRevert() external;
    function expectEmit(
        bool checkTopic1,
        bool checkTopic2,
        bool checkTopic3,
        bool checkData
    ) external;

    // Signing helper
    function sign(uint256 privateKey, bytes32 digest)
        external
        returns (uint8 v, bytes32 r, bytes32 s);

    function addr(uint256 privateKey) external returns (address);

    // Logging / debugging
    function recordLogs() external;
    function getRecordedLogs() external returns (Log[] memory);
    function label(address, string calldata) external;

    // Snapshots
    function snapshot() external returns (uint256);
    function revertTo(uint256 snapshotId) external returns (bool);

    struct Log {
        bytes32[] topics;
        bytes data;
        address emitter;
    }

    // Broadcast helpers (used in scripts)
    function startBroadcast() external;
    function startBroadcast(address signer) external;
    function startBroadcast(uint256 privateKey) external;
    function stopBroadcast() external;
    function broadcast() external;
}
