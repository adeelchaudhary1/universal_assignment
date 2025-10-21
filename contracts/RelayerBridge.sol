// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "openzeppelin-contracts/access/Ownable.sol";
import {ECDSA} from "openzeppelin-contracts/utils/cryptography/ECDSA.sol";

import {WrappedUSDX} from "./WrappedUSDX.sol";
import {SpotOracle} from "./SpotOracle.sol";

contract RelayerBridge is Ownable {
    using ECDSA for bytes32;

    bytes32 private constant MINT_TYPEHASH = keccak256("UNIVERSAL_MINT");
    bytes32 private constant PRICE_TYPEHASH = keccak256("UNIVERSAL_PRICE");

    WrappedUSDX public immutable WRAPPED;
    SpotOracle public immutable ORACLE;

    address public bridgeSigner;

    event BridgeSignerUpdated(address indexed newSigner);
    event RemoteMint(address indexed to, uint256 amount, uint256 nonce);
    event PriceRelayed(uint256 price, uint256 expiry);

    constructor(
        WrappedUSDX _wrapped,
        SpotOracle _oracle,
        address owner_,
        address signer_
    ) Ownable(owner_) {
        WRAPPED = _wrapped;
        ORACLE = _oracle;
        bridgeSigner = signer_;
    }

    function setBridgeSigner(address newSigner) external onlyOwner {
        bridgeSigner = newSigner;
        emit BridgeSignerUpdated(newSigner);
    }

    function mintFromRemote(address to, uint256 amount, uint256 nonce, bytes calldata signature)
        external
    {
        bytes32 digest = keccak256(abi.encodePacked(MINT_TYPEHASH, address(this), to, amount, nonce));
        digest = digest.toEthSignedMessageHash();

        address recovered = ECDSA.recover(digest, signature);
        require(recovered == bridgeSigner, "Bridge: bad signature");

        // VULNERABILITY: Nonce/digest is never recorded, so signatures can be replayed.
        WRAPPED.bridgeMint(to, amount);

        emit RemoteMint(to, amount, nonce);
    }

    function pushPrice(uint256 price, uint256 expiry, bytes calldata signature) external {
        // forge-disable-next-line asm-keccak256
        bytes32 digest =
            keccak256(abi.encodePacked(PRICE_TYPEHASH, address(this), price, expiry));
        digest = digest.toEthSignedMessageHash();

        address recovered = ECDSA.recover(digest, signature);
        require(recovered == bridgeSigner, "Bridge: bad signer");
        require(block.timestamp <= expiry, "Bridge: expired message");

        // VULNERABILITY: Price messages do not have nonce tracking and can be replayed
        // while still within expiry, enabling strategic price manipulation.
        ORACLE.updatePrice(price, block.timestamp);

        emit PriceRelayed(price, expiry);
    }
}
