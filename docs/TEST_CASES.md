# Test cases – CertificateRegistry

| ID | Test case | Loại | Kết quả mong đợi |
|---|---|---|---|
| TC01 | Deployer trở thành owner | Hợp lệ | `owner()` đúng |
| TC02 | Owner cấp quyền issuer | Hợp lệ | `issuers[address] = true` |
| TC03 | Issuer tạo chứng nhận | Hợp lệ | Lưu state + event |
| TC04 | Tra cứu chứng nhận | Hợp lệ | Trả đúng struct |
| TC05 | Issuer thu hồi chứng nhận của mình | Hợp lệ | Status = Revoked |
| TC06 | Owner thu hồi chứng nhận | Hợp lệ | Thành công |
| TC07 | Stranger phát hành | Không hợp lệ | `UnauthorizedIssuer` |
| TC08 | Non-owner cấp issuer | Không hợp lệ | `NotOwner` |
| TC09 | Zero address issuer | Không hợp lệ | Revert require |
| TC10 | Student name rỗng | Không hợp lệ | Revert require |
| TC11 | Course name rỗng | Không hợp lệ | Revert require |
| TC12 | ID trùng | Không hợp lệ | `CertificateAlreadyExists` |
| TC13 | ID không tồn tại | Không hợp lệ | `CertificateNotFound` |
| TC14 | Stranger revoke | Không hợp lệ | `CannotRevokeCertificate` |
| TC15 | Revoke hai lần | Không hợp lệ | `CertificateAlreadyRevoked` |
| TC16 | Revoke ID không tồn tại | Không hợp lệ | `CertificateNotFound` |
