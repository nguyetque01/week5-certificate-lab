# Week 5 – Solidity Fundamentals: Training Certificate Registry

Repository thực hành **Tuần 5 – Lập trình Solidity căn bản** cho môn Công Nghệ Blockchain.

## Mục tiêu

Xây dựng smart contract quản lý chứng nhận đào tạo với các chức năng:

- Tạo chứng nhận.
- Tra cứu chứng nhận.
- Thu hồi chứng nhận.
- Ghi event.
- Kiểm soát quyền phát hành.
- Unit test cho cả đường đi hợp lệ và không hợp lệ.

Repository đồng thời minh họa:

- Kiểu dữ liệu, state variable, function.
- Visibility và mutability.
- Mapping, array, struct, enum.
- Constructor, modifier, event.
- `require`, `revert`, `assert`, custom error.
- `storage`, `memory`, `calldata`.
- Inheritance, interface, library.

## Cấu trúc

```text
week5-certificate-lab/
├── foundry.toml
├── .env.example
├── src/
│   ├── CertificateRegistry.sol
│   ├── access/
│   │   └── Owned.sol
│   ├── interfaces/
│   │   └── ICertificateRegistry.sol
│   └── libraries/
│       └── CertificateIdLib.sol
├── test/
│   ├── TestBase.sol
│   ├── CertificateRegistry.t.sol
│   └── CertificateIdLib.t.sol
├── script/
│   └── Deploy.s.sol
├── scripts/
│   └── demo-local.sh
└── docs/
    ├── AI_REVIEW.md
    └── TEST_CASES.md
```

> Bộ test tự khai báo các Foundry cheatcode cần thiết nên **không bắt buộc cài `forge-std`**.

## 1. Kiểm tra Foundry

```bash
forge --version
cast --version
anvil --version
```

## 2. Format, build và test

```bash
cd week5-certificate-lab
forge fmt
forge build
forge test
forge test -vv
```

Chạy riêng một test:

```bash
forge test --match-test testUnauthorizedAddressCannotIssue -vv
```

## 3. Deploy lên Anvil local

### Terminal A

```bash
anvil
```

### Terminal B

```bash
cd week5-certificate-lab
cp .env.example .env
set -a
source .env
set +a

forge script script/Deploy.s.sol:Deploy \
  --rpc-url "$RPC_URL" \
  --broadcast
```

Sau khi deploy, lấy địa chỉ contract từ output/broadcast và gán:

```bash
export CONTRACT_ADDRESS=0x...
```

## 4. Tương tác bằng Cast

Tạo ID:

```bash
export CERT_ID=$(cast keccak "CERT-001")
echo $CERT_ID
```

Phát hành:

```bash
cast send "$CONTRACT_ADDRESS" \
  "issueCertificate(bytes32,string,string)" \
  "$CERT_ID" "Nguyen Van A" "Solidity Fundamentals" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"
```

Đọc tổng số chứng nhận:

```bash
cast call "$CONTRACT_ADDRESS" \
  "totalCertificates()(uint256)" \
  --rpc-url "$RPC_URL"
```

Tra cứu struct:

```bash
cast call "$CONTRACT_ADDRESS" \
  "getCertificate(bytes32)((bytes32,string,string,uint64,uint64,address,uint8))" \
  "$CERT_ID" \
  --rpc-url "$RPC_URL"
```

Thu hồi:

```bash
cast send "$CONTRACT_ADDRESS" \
  "revokeCertificate(bytes32)" \
  "$CERT_ID" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"
```

Hoặc chạy script demo sau khi export `CONTRACT_ADDRESS`:

```bash
./scripts/demo-local.sh
```

## 5. Gợi ý ảnh minh chứng cho báo cáo

1. Cấu trúc project sau khi tạo.
2. `CertificateRegistry.sol` trong VS Code.
3. `forge build` thành công.
4. File unit test.
5. `forge test` toàn bộ PASS.
6. Test unauthorized issuer.
7. Test duplicate/invalid data.
8. Test revoke.
9. Deploy lên Anvil.
10. `cast call` tra cứu certificate.

## 6. Hoạt động AI

Xem [`docs/AI_REVIEW.md`](docs/AI_REVIEW.md).

## 7. Lưu ý bảo mật

Private key trong `.env.example` là **test key mặc định của Anvil** và chỉ dùng cho local development. Tuyệt đối không đưa private key hoặc seed phrase thật vào source/repository.
