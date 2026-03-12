#!/bin/bash

set -e

USER_NAME=$1
GROUP_NAME=$2
CLUSTER_NAME=$(kubectl config view -o jsonpath='{.contexts[?(@.name=="'$(kubectl config current-context)'")].context.cluster}')

if [ -z "$USER_NAME" ] || [ -z "$GROUP_NAME" ]; then
  echo "Usage: $0 <username> <group>"
  exit 1
fi

echo "Creating Kubernetes user: $USER_NAME (group: $GROUP_NAME)"

# 1. Generate private key
openssl genrsa -out ${USER_NAME}.key 2048

# 2. Generate CSR
openssl req -new -key ${USER_NAME}.key \
  -out ${USER_NAME}.csr \
  -subj "/CN=${USER_NAME}/O=${GROUP_NAME}"

# 3. Encode CSR
CSR=$(cat ${USER_NAME}.csr | base64 | tr -d '\n')

# 4. Create CSR manifest
cat <<EOF > ${USER_NAME}-csr.yaml
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${USER_NAME}
spec:
  groups:
  - system:authenticated
  request: ${CSR}
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
EOF

# 5. Apply CSR
kubectl apply -f ${USER_NAME}-csr.yaml

# 6. Approve CSR
kubectl certificate approve ${USER_NAME}

# 7. Extract certificate
kubectl get csr ${USER_NAME} \
  -o jsonpath='{.status.certificate}' \
  | base64 -d > ${USER_NAME}.crt

# 8. Add user to kubeconfig
kubectl config set-credentials ${USER_NAME} \
  --client-certificate=${USER_NAME}.crt \
  --client-key=${USER_NAME}.key

# 9. Create context
kubectl config set-context ${USER_NAME}-context \
  --cluster=${CLUSTER_NAME} \
  --user=${USER_NAME}

echo "User ${USER_NAME} created successfully."
echo "Use context:"
echo "kubectl config use-context ${USER_NAME}-context"