# Hoạt động AI – Review smart contract do LLM sinh

## 1. Prompt sinh bản đầu

> Hãy viết một smart contract Solidity 0.8.x quản lý chứng nhận đào tạo. Yêu cầu: tạo chứng nhận, tra cứu chứng nhận, thu hồi chứng nhận và ghi event. Contract cần có owner và issuer. Viết code ngắn gọn, chưa cần unit test.

## 2. Các lỗi/rủi ro cần review

- Có chặn người không có quyền phát hành hay không?
- Owner có phải là chủ thể duy nhất được cấp/thu quyền issuer hay không?
- Có chặn `address(0)` khi cấp quyền không?
- Certificate ID có bị trùng không?
- Tên học viên/khóa học có thể rỗng không?
- Thu hồi có giữ lại dữ liệu cũ hay xóa chứng nhận?
- Có chặn thu hồi lần thứ hai không?
- Event có đủ trường indexed để truy vấn không?
- Error handling có phân biệt từng nguyên nhân thất bại không?
- `storage`, `memory`, `calldata` đã dùng đúng nơi chưa?

## 3. Đặc tả viết lại

1. Deployer là owner và issuer ban đầu.
2. Chỉ owner được cấp/thu quyền issuer; không chấp nhận `address(0)`.
3. Chỉ issuer được tạo certificate.
4. Certificate ID phải duy nhất.
5. `studentName` và `courseName` không được rỗng.
6. Certificate lưu `issuer`, `issuedAt`, `revokedAt`, `status`.
7. Chỉ owner hoặc issuer gốc được thu hồi.
8. Không được thu hồi certificate không tồn tại hoặc đã thu hồi.
9. Mọi thay đổi quyền, phát hành và thu hồi phải emit event.
10. Có unit test cho từng rule hợp lệ và không hợp lệ.

## 4. Test bổ sung

Repository có test cho:

- Owner/deployer.
- Cấp quyền issuer.
- Phát hành hợp lệ.
- Thu hồi bởi issuer.
- Thu hồi bởi owner.
- Unauthorized issuer.
- Non-owner cấp quyền.
- Zero-address issuer.
- Tên học viên/khóa học rỗng.
- Certificate ID trùng.
- Certificate không tồn tại.
- Stranger thu hồi.
- Thu hồi hai lần.

## 5. Giải thích thay đổi

- `onlyIssuer`: khóa đường ghi dữ liệu cho issuer hợp lệ.
- `onlyOwner`: giới hạn quản trị danh sách issuer.
- `custom error`: giúp phân biệt nguyên nhân lỗi và dễ kiểm thử selector.
- `event`: tạo log cho hệ thống ngoài chain theo dõi.
- `storage`: cập nhật trực tiếp certificate khi revoke.
- `memory`: trả bản sao certificate ở hàm view.
- `calldata`: đọc input string của external function mà không cần copy sang memory.
- Unit test: dùng làm bằng chứng đặc tả được thực thi đúng thay vì tin trực tiếp output LLM.
