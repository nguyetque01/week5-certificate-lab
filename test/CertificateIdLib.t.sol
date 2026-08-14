// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {TestBase} from "./TestBase.sol";
import {CertificateIdLib} from "../src/libraries/CertificateIdLib.sol";

contract CertificateIdLibTest is TestBase {
    function testSameInputProducesSameId() public pure {
        bytes32 id1 = CertificateIdLib.generate("SV001", "SOL101", 1);
        bytes32 id2 = CertificateIdLib.generate("SV001", "SOL101", 1);
        assertEq(id1, id2);
    }

    function testDifferentSaltProducesDifferentId() public pure {
        bytes32 id1 = CertificateIdLib.generate("SV001", "SOL101", 1);
        bytes32 id2 = CertificateIdLib.generate("SV001", "SOL101", 2);
        assertTrue(id1 != id2);
    }
}
