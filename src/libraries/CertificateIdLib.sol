// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title CertificateIdLib
/// @notice Library minh họa hàm pure và tái sử dụng logic tạo mã chứng nhận.
library CertificateIdLib {
    function generate(
        string memory studentCode,
        string memory courseCode,
        uint256 salt
    ) internal pure returns (bytes32) {
        return keccak256(abi.encode(studentCode, courseCode, salt));
    }
}
