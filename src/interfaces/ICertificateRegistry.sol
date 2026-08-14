// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title ICertificateRegistry
/// @notice Interface cho nghiệp vụ quản lý chứng nhận đào tạo.
interface ICertificateRegistry {
    enum CertificateStatus {
        Active,
        Revoked
    }

    struct Certificate {
        bytes32 id;
        string studentName;
        string courseName;
        uint64 issuedAt;
        uint64 revokedAt;
        address issuer;
        CertificateStatus status;
    }

    function issueCertificate(
        bytes32 id,
        string calldata studentName,
        string calldata courseName
    ) external;

    function getCertificate(bytes32 id) external view returns (Certificate memory);

    function revokeCertificate(bytes32 id) external;

    function totalCertificates() external view returns (uint256);
}
