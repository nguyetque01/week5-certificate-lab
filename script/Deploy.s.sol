// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CertificateRegistry} from "../src/CertificateRegistry.sol";

interface VmScript {
    function envUint(string calldata name) external returns (uint256 value);
    function startBroadcast(uint256 privateKey) external;
    function stopBroadcast() external;
}

/// @notice Script deploy không phụ thuộc forge-std.
contract Deploy {
    function run() external returns (CertificateRegistry registry) {
        VmScript vm = VmScript(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

        uint256 privateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(privateKey);
        registry = new CertificateRegistry();
        vm.stopBroadcast();
    }
}
