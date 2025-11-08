#!/bin/bash

set -e

echo "======================================"
echo "ArgoCD Uninstallation Script"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="argocd"
RELEASE_NAME="argocd"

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

# Confirm uninstallation
echo -e "${YELLOW}This will uninstall ArgoCD from namespace: ${NAMESPACE}${NC}"
read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}Uninstallation cancelled${NC}"
    exit 1
fi

# Uninstall ArgoCD Helm release
echo -e "\n${YELLOW}Uninstalling ArgoCD Helm release...${NC}"
if helm list -n ${NAMESPACE} | grep -q ${RELEASE_NAME}; then
    helm uninstall ${RELEASE_NAME} -n ${NAMESPACE}
    echo -e "${GREEN}✓ ArgoCD Helm release uninstalled${NC}"
else
    echo -e "${YELLOW}ArgoCD Helm release not found${NC}"
fi

# Delete namespace
echo -e "\n${YELLOW}Deleting namespace ${NAMESPACE}...${NC}"
read -p "Do you want to delete the namespace ${NAMESPACE}? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl delete namespace ${NAMESPACE} --ignore-not-found=true
    echo -e "${GREEN}✓ Namespace ${NAMESPACE} deleted${NC}"
else
    echo -e "${YELLOW}Namespace ${NAMESPACE} kept${NC}"
fi

echo -e "\n${GREEN}Uninstallation completed!${NC}"
