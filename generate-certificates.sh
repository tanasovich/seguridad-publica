#!/usr/bin/env bash
set -euo pipefail

PKI_DIR="${1:-./certificates}"
CA_CN="Valentine Tanasovich Local CA"
PRIMARY_DOMAIN="git.public-safety.local"
SECONDARY_DOMAIN="jenkins.public-safety.local"

mkdir -p "$PKI_DIR"
cd "$PKI_DIR"

# 1. Generate ECDSA (P-256) CA private key and self-signed root certificate (if not already present)
if [[ ! -f ca.key || ! -f ca.crt ]]; then
  openssl ecparam -name prime256v1 -genkey -noout -out ca.key
  chmod 600 ca.key
  openssl req -x509 -new -key ca.key -sha256 -days 1825 \
    -subj "/CN=${CA_CN}" \
    -out ca.crt
fi

# 2. Write CSR config with Subject Alternative Names
cat > san.cnf <<EOF
[req]
default_bits       = 2048
prompt             = no
default_md         = sha256
req_extensions     = req_ext
distinguished_name = dn

[dn]
CN = ${PRIMARY_DOMAIN}

[req_ext]
subjectAltName = @alt_names

[alt_names]
DNS.1 = ${PRIMARY_DOMAIN}
DNS.2 = ${SECONDARY_DOMAIN}
EOF

# 3. Write signing extensions config
cat > ext.cnf <<EOF
authorityKeyIdentifier = keyid,issuer
basicConstraints       = CA:FALSE
keyUsage               = digitalSignature, keyEncipherment
extendedKeyUsage       = serverAuth
subjectAltName         = @alt_names

[alt_names]
DNS.1 = ${PRIMARY_DOMAIN}
DNS.2 = ${SECONDARY_DOMAIN}
EOF

# 4. Generate server private key and CSR
openssl ecparam -name prime256v1 -genkey -noout -out server.key
chmod 600 server.key
openssl req -new -key server.key -config san.cnf -out server.csr

# 5. Sign server certificate with the CA
if [[ -f ca.srl ]]; then
  SERIAL_OPT=(-CAserial ca.srl)
else
  SERIAL_OPT=(-CAcreateserial)
fi

openssl x509 -req -in server.csr \
  -CA ca.crt -CAkey ca.key "${SERIAL_OPT[@]}" \
  -out server.crt -days 825 -sha256 -extfile ext.cnf

# 6. Verify the generated certificate
openssl verify -CAfile ca.crt server.crt
openssl x509 -in server.crt -noout -subject -dates -ext subjectAltName
