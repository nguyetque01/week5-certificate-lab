// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {TestBase} from "./TestBase.sol";
import {CertificateRegistry} from "../src/CertificateRegistry.sol";
import {ICertificateRegistry} from "../src/interfaces/ICertificateRegistry.sol";
import {Owned} from "../src/access/Owned.sol";

contract CertificateRegistryTest is TestBase {
    CertificateRegistry internal registry;

    address internal owner = address(0xA11CE);
    address internal issuer = address(0xB0B);
    address internal stranger = address(0xCAFE);

    bytes32 internal certId = keccak256("CERT-001");

    event IssuerAuthorizationChanged(address indexed issuer, bool authorized);

    event CertificateIssued(
        bytes32 indexed id,
        address indexed issuer,
        string studentName,
        string courseName
    );

    event CertificateRevoked(bytes32 indexed id, address indexed revokedBy, uint64 revokedAt);

    function setUp() public {
        vm.prank(owner);
        registry = new CertificateRegistry();

        vm.prank(owner);
        registry.setIssuer(issuer, true);
    }

    // -------------------------
    // Happy paths
    // -------------------------

    function testOwnerIsDeployer() public view {
        assertEq(registry.owner(), owner);
    }

    function testOwnerCanAuthorizeIssuer() public {
        address newIssuer = address(0x1234);

        vm.expectEmit(true, false, false, true);
        emit IssuerAuthorizationChanged(newIssuer, true);

        vm.prank(owner);
        registry.setIssuer(newIssuer, true);

        assertTrue(registry.issuers(newIssuer));
    }

    function testAuthorizedIssuerCanIssueCertificate() public {
        vm.expectEmit(true, true, false, true);
        emit CertificateIssued(
            certId,
            issuer,
            "Nguyen Van A",
            "Solidity Fundamentals"
        );

        vm.prank(issuer);
        registry.issueCertificate(
            certId,
            "Nguyen Van A",
            "Solidity Fundamentals"
        );

        ICertificateRegistry.Certificate memory cert = registry.getCertificate(certId);

        assertEq(cert.id, certId);
        assertEq(cert.studentName, "Nguyen Van A");
        assertEq(cert.courseName, "Solidity Fundamentals");
        assertEq(cert.issuer, issuer);
        assertEq(
            uint256(cert.status),
            uint256(ICertificateRegistry.CertificateStatus.Active)
        );
        assertEq(registry.totalCertificates(), 1);
        assertEq(registry.certificateIdAt(0), certId);
        assertTrue(registry.isValid(certId));
    }

    function testIssuerCanRevokeOwnCertificate() public {
        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");

        uint256 revokeTime = 1_800_000_000;
        vm.warp(revokeTime);

        vm.expectEmit(true, true, false, true);
        emit CertificateRevoked(certId, issuer, uint64(revokeTime));

        vm.prank(issuer);
        registry.revokeCertificate(certId);

        ICertificateRegistry.Certificate memory cert = registry.getCertificate(certId);

        assertEq(
            uint256(cert.status),
            uint256(ICertificateRegistry.CertificateStatus.Revoked)
        );
        assertEq(uint256(cert.revokedAt), revokeTime);
        assertFalse(registry.isValid(certId));
    }

    function testOwnerCanRevokeAnyCertificate() public {
        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");

        vm.prank(owner);
        registry.revokeCertificate(certId);

        ICertificateRegistry.Certificate memory cert = registry.getCertificate(certId);
        assertEq(
            uint256(cert.status),
            uint256(ICertificateRegistry.CertificateStatus.Revoked)
        );
    }

    // -------------------------
    // Invalid paths
    // -------------------------

    function testUnauthorizedAddressCannotIssue() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.UnauthorizedIssuer.selector,
                stranger
            )
        );

        vm.prank(stranger);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");
    }

    function testNonOwnerCannotAuthorizeIssuer() public {
        address newIssuer = address(0x1234);

        vm.expectRevert(
            abi.encodeWithSelector(Owned.NotOwner.selector, stranger)
        );

        vm.prank(stranger);
        registry.setIssuer(newIssuer, true);
    }

    function testCannotUseZeroAddressAsIssuer() public {
        vm.expectRevert(
            abi.encodeWithSignature("Error(string)", "Issuer cannot be zero")
        );

        vm.prank(owner);
        registry.setIssuer(address(0), true);
    }

    function testStudentNameCannotBeEmpty() public {
        vm.expectRevert(
            abi.encodeWithSignature("Error(string)", "Student name required")
        );

        vm.prank(issuer);
        registry.issueCertificate(certId, "", "Solidity");
    }

    function testCourseNameCannotBeEmpty() public {
        vm.expectRevert(
            abi.encodeWithSignature("Error(string)", "Course name required")
        );

        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "");
    }

    function testCannotIssueDuplicateCertificateId() public {
        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");

        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.CertificateAlreadyExists.selector,
                certId
            )
        );

        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van B", "Blockchain");
    }

    function testGetUnknownCertificateReverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.CertificateNotFound.selector,
                certId
            )
        );

        registry.getCertificate(certId);
    }

    function testStrangerCannotRevokeCertificate() public {
        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");

        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.CannotRevokeCertificate.selector,
                stranger,
                certId
            )
        );

        vm.prank(stranger);
        registry.revokeCertificate(certId);
    }

    function testCannotRevokeTwice() public {
        vm.prank(issuer);
        registry.issueCertificate(certId, "Nguyen Van A", "Solidity");

        vm.prank(issuer);
        registry.revokeCertificate(certId);

        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.CertificateAlreadyRevoked.selector,
                certId
            )
        );

        vm.prank(issuer);
        registry.revokeCertificate(certId);
    }

    function testRevokeUnknownCertificateReverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                CertificateRegistry.CertificateNotFound.selector,
                certId
            )
        );

        vm.prank(owner);
        registry.revokeCertificate(certId);
    }
}
