// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Owned} from "./access/Owned.sol";
import {ICertificateRegistry} from "./interfaces/ICertificateRegistry.sol";

/// @title CertificateRegistry
/// @notice Smart contract quản lý chứng nhận đào tạo cho bài thực hành Solidity căn bản.
contract CertificateRegistry is Owned, ICertificateRegistry {
    mapping(bytes32 => Certificate) private certificates;
    bytes32[] private certificateIds;
    mapping(address => bool) public issuers;

    error UnauthorizedIssuer(address caller);
    error CertificateAlreadyExists(bytes32 id);
    error CertificateNotFound(bytes32 id);
    error CertificateAlreadyRevoked(bytes32 id);
    error CannotRevokeCertificate(address caller, bytes32 id);

    event IssuerAuthorizationChanged(address indexed issuer, bool authorized);

    event CertificateIssued(
        bytes32 indexed id,
        address indexed issuer,
        string studentName,
        string courseName
    );

    event CertificateRevoked(bytes32 indexed id, address indexed revokedBy, uint64 revokedAt);

    modifier onlyIssuer() {
        if (!issuers[msg.sender]) {
            revert UnauthorizedIssuer(msg.sender);
        }
        _;
    }

    constructor() {
        issuers[msg.sender] = true;
        emit IssuerAuthorizationChanged(msg.sender, true);
    }

    /// @notice Owner cấp hoặc thu quyền phát hành chứng nhận.
    function setIssuer(address issuer, bool authorized) external onlyOwner {
        require(issuer != address(0), "Issuer cannot be zero");

        issuers[issuer] = authorized;
        emit IssuerAuthorizationChanged(issuer, authorized);
    }

    /// @notice Issuer tạo một chứng nhận mới.
    function issueCertificate(
        bytes32 id,
        string calldata studentName,
        string calldata courseName
    ) external override onlyIssuer {
        require(bytes(studentName).length > 0, "Student name required");
        require(bytes(courseName).length > 0, "Course name required");

        if (certificates[id].issuer != address(0)) {
            revert CertificateAlreadyExists(id);
        }

        certificates[id] = Certificate({
            id: id,
            studentName: studentName,
            courseName: courseName,
            issuedAt: uint64(block.timestamp),
            revokedAt: 0,
            issuer: msg.sender,
            status: CertificateStatus.Active
        });

        certificateIds.push(id);

        // Invariant nội bộ: certificate vừa ghi phải luôn có issuer khác zero.
        assert(certificates[id].issuer != address(0));

        emit CertificateIssued(id, msg.sender, studentName, courseName);
    }

    /// @notice Tra cứu chứng nhận theo ID.
    function getCertificate(bytes32 id)
        external
        view
        override
        returns (Certificate memory)
    {
        Certificate memory certificate = certificates[id];

        if (certificate.issuer == address(0)) {
            revert CertificateNotFound(id);
        }

        return certificate;
    }

    /// @notice Owner hoặc issuer đã phát hành được quyền thu hồi chứng nhận.
    function revokeCertificate(bytes32 id) external override {
        Certificate storage certificate = certificates[id];

        if (certificate.issuer == address(0)) {
            revert CertificateNotFound(id);
        }

        if (certificate.status == CertificateStatus.Revoked) {
            revert CertificateAlreadyRevoked(id);
        }

        if (msg.sender != owner && msg.sender != certificate.issuer) {
            revert CannotRevokeCertificate(msg.sender, id);
        }

        certificate.status = CertificateStatus.Revoked;
        certificate.revokedAt = uint64(block.timestamp);

        emit CertificateRevoked(id, msg.sender, certificate.revokedAt);
    }

    function totalCertificates() external view override returns (uint256) {
        return certificateIds.length;
    }

    function certificateIdAt(uint256 index) external view returns (bytes32) {
        return certificateIds[index];
    }

    function isValid(bytes32 id) external view returns (bool) {
        Certificate memory certificate = certificates[id];
        return
            certificate.issuer != address(0) &&
            certificate.status == CertificateStatus.Active;
    }
}
