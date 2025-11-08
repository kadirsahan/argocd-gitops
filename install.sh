#!/bin/bash

set -e

echo "======================================"
echo "ArgoCD Installation Script (Local)"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="argocd"
RELEASE_NAME="argocd"
HELM_REPO="https://argoproj.github.io/argo-helm"
CHART_NAME="argo/argo-cd"
VALUES_FILE="values-local.yaml"

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed${NC}"
    exit 1
fi

# Check if helm is available
if ! command -v helm &> /dev/null; then
    echo -e "${RED}Error: helm is not installed${NC}"
    exit 1
fi

# Check if Kubernetes cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}Error: Cannot connect to Kubernetes cluster${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Prerequisites check passed${NC}"

# Add ArgoCD Helm repository
echo -e "\n${YELLOW}Adding ArgoCD Helm repository...${NC}"
helm repo add argo ${HELM_REPO} 2>/dev/null || helm repo add argo ${HELM_REPO}
helm repo update

# Create namespace if it doesn't exist
echo -e "\n${YELLOW}Creating namespace ${NAMESPACE}...${NC}"
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
echo -e "\n${YELLOW}Installing ArgoCD...${NC}"
helm upgrade --install ${RELEASE_NAME} ${CHART_NAME} \
    --namespace ${NAMESPACE} \
    --values ${VALUES_FILE} \
    --wait \
    --timeout 10m

echo -e "\n${GREEN}✓ ArgoCD installed successfully!${NC}"

# Get initial admin password
echo -e "\n${YELLOW}Retrieving initial admin password...${NC}"
ADMIN_PASSWORD=$(kubectl -n ${NAMESPACE} get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" 2>/dev/null | base64 -d)

if [ -z "$ADMIN_PASSWORD" ]; then
    echo -e "${RED}Warning: Could not retrieve admin password${NC}"
    echo -e "You can manually retrieve it with:"
    echo -e "kubectl -n ${NAMESPACE} get secret argocd-initial-admin-secret -o jsonpath=\"{.data.password}\" | base64 -d"
else
    echo -e "${GREEN}Admin Username: admin${NC}"
    echo -e "${GREEN}Admin Password: ${ADMIN_PASSWORD}${NC}"
fi

# Get NodePort
HTTP_PORT=$(kubectl -n ${NAMESPACE} get svc ${RELEASE_NAME}-server -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
HTTPS_PORT=$(kubectl -n ${NAMESPACE} get svc ${RELEASE_NAME}-server -o jsonpath='{.spec.ports[?(@.name=="https")].nodePort}')

echo -e "\n${GREEN}======================================"
echo -e "ArgoCD Access Information"
echo -e "======================================${NC}"
echo -e "HTTP URL:  http://localhost:${HTTP_PORT}"
echo -e "HTTPS URL: https://localhost:${HTTPS_PORT}"
echo -e "\n${YELLOW}Note: If using minikube, you may need to run 'minikube service ${RELEASE_NAME}-server -n ${NAMESPACE}'${NC}"

echo -e "\n${GREEN}Installation completed!${NC}"
