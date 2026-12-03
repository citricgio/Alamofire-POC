#!/bin/bash
set -e
cd "$(dirname "$0")"
mkdir -p certs && cd certs
O=/usr/bin/openssl
P12_PASSWORD="poc123"

# 1) CA
$O req -x509 -newkey rsa:2048 -nodes -sha256 -days 365 \
  -keyout ca.key -out ca.pem -subj "/CN=mTLS POC Local CA"

# 2) Certificado do servidor (localhost)
cat > server.ext <<EXT
basicConstraints=CA:FALSE
keyUsage=digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:localhost,IP:127.0.0.1
EXT
$O req -newkey rsa:2048 -nodes -sha256 -keyout server.key -out server.csr -subj "/CN=localhost"
$O x509 -req -in server.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
  -days 365 -sha256 -extfile server.ext -out server.pem

# 3) Certificado do cliente, exportado como .p12
cat > client.ext <<EXT
basicConstraints=CA:FALSE
keyUsage=digitalSignature
extendedKeyUsage=clientAuth
EXT
$O req -newkey rsa:2048 -nodes -sha256 -keyout client.key -out client.csr -subj "/CN=poc-client"
$O x509 -req -in client.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
  -days 365 -sha256 -extfile client.ext -out client.pem
$O pkcs12 -export -inkey client.key -in client.pem -certfile ca.pem \
  -name poc-client -passout pass:$P12_PASSWORD -out client.p12

rm -f *.csr *.ext *.srl
echo "OK: certs em $(pwd)"
