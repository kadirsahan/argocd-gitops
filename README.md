# ArgoCD GitOps

ArgoCD installation and configuration for local Kubernetes cluster using Helm.

## Overview

This repository contains the configuration and installation scripts for deploying ArgoCD on a local Kubernetes cluster. ArgoCD is configured to use NodePort for external access, making it suitable for local development environments.

## Prerequisites

- Kubernetes cluster (minikube, kind, k3s, or similar)
- kubectl installed and configured
- Helm 3.x installed
- bash shell

## Repository Structure

```
argocd-gitops/
├── values-local.yaml    # Helm values for local deployment with NodePort
├── install.sh           # Installation script
├── uninstall.sh         # Uninstallation script
└── README.md            # This file
```

## Installation

### Quick Start

1. Clone this repository:
```bash
git clone https://github.com/kadirsahan/argocd-gitops.git
cd argocd-gitops
```

2. Make the installation script executable and run it:
```bash
chmod +x install.sh
./install.sh
```

The script will:
- Verify prerequisites (kubectl, helm, cluster connectivity)
- Add the ArgoCD Helm repository
- Create the `argocd` namespace
- Install ArgoCD using Helm with local values
- Display the admin credentials and access URLs

### Manual Installation

If you prefer to install manually:

```bash
# Add Helm repository
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

# Create namespace
kubectl create namespace argocd

# Install ArgoCD
helm install argocd argo/argo-cd \
  --namespace argocd \
  --values values-local.yaml \
  --wait
```

## Accessing ArgoCD

After installation, ArgoCD will be accessible via NodePort:

- **HTTP**: http://localhost:30080
- **HTTPS**: https://localhost:30443

### Credentials

- **Username**: `admin`
- **Password**: Retrieved automatically by the install script, or manually with:
```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Minikube Users

If using minikube, you may need to run:
```bash
minikube service argocd-server -n argocd
```

## Configuration

### values-local.yaml

The `values-local.yaml` file contains the following key configurations:

- **NodePort Service**: HTTP on port 30080, HTTPS on port 30443
- **Single Replica**: All components run with 1 replica (suitable for local development)
- **Insecure Mode**: TLS disabled for easier local access
- **Dex Disabled**: SSO disabled for local setup

You can customize these values based on your requirements.

## Uninstallation

To remove ArgoCD from your cluster:

```bash
chmod +x uninstall.sh
./uninstall.sh
```

The script will:
- Prompt for confirmation
- Uninstall the ArgoCD Helm release
- Optionally delete the `argocd` namespace

## Next Steps

After installing ArgoCD, you can:

1. **Create Applications**: Define applications in other repositories (e.g., `kraft-kafka-server`, `kafka-connect`)
2. **Use App-of-Apps Pattern**: Deploy multiple applications through a single root application
3. **Configure Git Repositories**: Add your Git repositories to ArgoCD for GitOps workflows

## Troubleshooting

### Cannot Access ArgoCD UI

- Check if the pods are running: `kubectl get pods -n argocd`
- Verify the service: `kubectl get svc -n argocd`
- Check the NodePort: `kubectl get svc argocd-server -n argocd`

### Pods Not Starting

- Check pod logs: `kubectl logs -n argocd <pod-name>`
- Describe the pod: `kubectl describe pod -n argocd <pod-name>`
- Verify cluster resources: `kubectl top nodes`

### Helm Installation Failed

- Ensure Helm repository is added: `helm repo list`
- Update repositories: `helm repo update`
- Check Helm version: `helm version`

## Related Repositories

This repository is part of a larger infrastructure setup:

- [kraft-kafka-server](https://github.com/kadirsahan/kraft-kafka-server) - Kafka cluster with KRaft mode
- [kafka-connect](https://github.com/kadirsahan/kafka-connect) - Kafka Connect deployment

## License

MIT

## Author

kadirsahan
