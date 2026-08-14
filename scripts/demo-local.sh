#!/usr/bin/env bash
set -euo pipefail

RPC_URL="${RPC_URL:-http://127.0.0.1:8545}"
PRIVATE_KEY="${PRIVATE_KEY:-0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80}"

if [[ -z "${CONTRACT_ADDRESS:-}" ]]; then
  echo "Thiếu CONTRACT_ADDRESS. Hãy deploy contract trước rồi export CONTRACT_ADDRESS=0x..."
  exit 1
fi

CERT_ID=$(cast keccak "CERT-001")

echo "CERT_ID=$CERT_ID"

cast send "$CONTRACT_ADDRESS" \
  "issueCertificate(bytes32,string,string)" \
  "$CERT_ID" "Nguyen Van A" "Solidity Fundamentals" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"

cast call "$CONTRACT_ADDRESS" \
  "totalCertificates()(uint256)" \
  --rpc-url "$RPC_URL"

cast call "$CONTRACT_ADDRESS" \
  "getCertificate(bytes32)((bytes32,string,string,uint64,uint64,address,uint8))" \
  "$CERT_ID" \
  --rpc-url "$RPC_URL"

cast send "$CONTRACT_ADDRESS" \
  "revokeCertificate(bytes32)" \
  "$CERT_ID" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"
