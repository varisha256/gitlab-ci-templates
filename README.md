# GitLab CI Templates Library

[![GitLab CI](https://img.shields.io/badge/GitLab%20CI-Ready-fc6d26?logo=gitlab)](https://docs.gitlab.com/ee/ci/)
[![Terraform](https://img.shields.io/badge/Terraform-Supported-623CE4?logo=terraform)](https://www.terraform.io)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Supported-326CE5?logo=kubernetes)](https://kubernetes.io)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

> **Production-ready GitLab CI/CD templates** - Reusable pipeline components for Docker, Kubernetes, Terraform, Python, Node.js, Go, and security scanning.

## 🎯 What This Solves

Writing CI/CD pipelines from scratch is repetitive and error-prone. This library provides:

- ✅ **Pre-built templates** for common tech stacks
- ✅ **Security best practices** built-in (SAST, DAST, container scanning)
- ✅ **Multi-environment support** (staging, production with approvals)
- ✅ **GitOps ready** (Helm, ArgoCD patterns)
- ✅ **Cost optimization** (efficient caching, parallel jobs)

## 📋 Table of Contents

- [Quick Start](#-quick-start)
- [Available Templates](#-available-templates)
- [Usage Examples](#-usage-examples)
- [Configuration Reference](#-configuration-reference)
- [Best Practices](#-best-practices)

## 🚀 Quick Start

### 1. Add Templates to Your Project

**Option A: Git Submodule (Recommended)**
```bash
git submodule add https://github.com/varisha256/gitlab-ci-templates.git ci-templates
git commit -m "Add CI templates"
```

**Option B: Copy Templates**
```bash
# Copy specific templates you need
cp -r gitlab-ci-templates/templates/docker/ your-project/.gitlab/ci/
```

**Option C: Remote Include**
```yaml
# In your .gitlab-ci.yml
include:
  - remote: 'https://raw.githubusercontent.com/varisha256/gitlab-ci-templates/main/templates/docker/build-push.yml'
```

### 2. Include Templates in Your Pipeline

```yaml
# .gitlab-ci.yml
include:
  - local: 'ci-templates/templates/docker/build-push.yml'
  - local: 'ci-templates/templates/kubernetes/deploy.yml'

stages:
  - build
  - test
  - deploy

# Use the template jobs
# They're automatically available!
```

### 3. Configure Variables

```yaml
# In .gitlab-ci.yml or CI/CD Variables
variables:
  DOCKER_IMAGE_NAME: "myapp/backend"
  KUBE_CONTEXT_PROD: "prod-eks-cluster"
  TF_BACKEND_BUCKET: "my-terraform-state"
```

## 📦 Available Templates

### Docker Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `docker/build-push.yml` | Build and push Docker images | Containerized apps |
| `docker/build-push.yml#docker:build-multiarch` | Multi-architecture builds | ARM + AMD support |
| `docker/build-push.yml#docker:scan` | Trivy container scanning | Security compliance |

### Kubernetes Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `kubernetes/deploy.yml#k8s:deploy` | kubectl deployment | Simple deployments |
| `kubernetes/deploy.yml#k8s:helm-deploy` | Helm-based deployment | Chart-based releases |
| `kubernetes/deploy.yml#k8s:helm-deploy-canary` | Canary deployments | Gradual rollouts |
| `kubernetes/deploy.yml#k8s:rollback` | Manual rollback | Emergency recovery |

### Terraform Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `terraform/ci.yml#terraform:validate` | Format and validate | MR checks |
| `terraform/ci.yml#terraform:security-scan` | Checkov security scan | IaC security |
| `terraform/ci.yml#terraform:plan` | Create execution plan | Review changes |
| `terraform/ci.yml#terraform:apply` | Apply with approval | Production deploys |
| `terraform/ci.yml#terraform:drift-detection` | Scheduled drift check | Compliance |

### Security Templates

| Template | Description | Tool |
|----------|-------------|------|
| `security/scanning.yml#sast:semgrep` | SAST scanning | Semgrep |
| `security/scanning.yml#sast:sonarqube` | SonarQube integration | SonarQube |
| `security/scanning.yml#container:scan-trivy` | Container scanning | Trivy |
| `security/scanning.yml#secrets:detect` | Secret detection | Gitleaks |
| `security/scanning.yml#iac:scan-checkov` | IaC scanning | Checkov |
| `security/scanning.yml#dast:zap-scan` | DAST scanning | OWASP ZAP |

### Language-Specific Templates

| Template | Languages | Features |
|----------|-----------|----------|
| `python/ci.yml` | Python 3.x | Lint, test, security, PyPI publish |
| `nodejs/ci.yml` | Node.js 18-20 | Lint, test, build, npm publish |
| `golang/ci.yml` | Go 1.20+ | Lint, test, security, cross-compile |

## 📖 Usage Examples

### Example 1: Simple Docker Service

```yaml
# .gitlab-ci.yml
include:
  - local: 'templates/docker/build-push.yml'

variables:
  DOCKER_IMAGE_NAME: "myapp/api"
  DOCKERFILE_PATH: "src/Dockerfile"

stages:
  - build
  - deploy

# Docker build is automatic from template
# Just configure the variables!

deploy:
  image: bitnami/kubectl:latest
  stage: deploy
  script:
    - kubectl set image deployment/api api=$CI_REGISTRY/$DOCKER_IMAGE_NAME:$CI_COMMIT_SHORT_SHA
  rules:
    - if: $CI_COMMIT_TAG
```

### Example 2: Full Stack with Security

```yaml
# .gitlab-ci.yml
include:
  - local: 'templates/docker/build-push.yml'
  - local: 'templates/kubernetes/deploy.yml'
  - local: 'templates/security/scanning.yml'

stages:
  - test
  - build
  - scan
  - deploy

variables:
  DOCKER_IMAGE_NAME: "myapp/fullstack"
  SECURITY_SCAN_SEVERITY: "HIGH,CRITICAL"

# Security scans run on merge requests
sast:
  extends: .sast:semgrep

secrets:
  extends: .secrets:detect

# Build runs on all branches
build:
  extends: .docker_build_base

# Container scan after build
container-scan:
  extends: .container:scan-trivy
  needs: [build]

# Deploy to production (manual approval)
deploy:
  extends: .k8s:helm-deploy
  rules:
    - if: $CI_COMMIT_TAG
  when: manual
```

### Example 3: Terraform Infrastructure

```yaml
# .gitlab-ci.yml
include:
  - local: 'templates/terraform/ci.yml'

variables:
  TF_BACKEND_BUCKET: "mycompany-tf-state"
  TF_BACKEND_KEY: "prod/terraform.tfstate"
  TF_AUTO_APPROVE: "false"  # Require manual approval

stages:
  - validate
  - plan
  - apply

# Validate on MRs
validate:
  extends: .terraform_base
  stage: validate

# Plan shows changes
plan:
  extends: .terraform_base
  stage: plan

# Apply requires approval
apply:
  extends: .terraform_base
  stage: apply
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  when: manual
```

### Example 4: Python Microservice

```yaml
# .gitlab-ci.yml
include:
  - local: 'templates/python/ci.yml'

variables:
  PYTHON_VERSION: "3.11"
  PYTEST_ADDOPTS: "--cov=src/ --cov-report=xml"

stages:
  - test
  - build
  - deploy

# All test jobs from template
lint:
  extends: .python:lint

test:
  extends: .python:test

security:
  extends: .python:security

# Build wheel on tags
build:
  extends: .python:build
  rules:
    - if: $CI_COMMIT_TAG

# Publish to PyPI
publish:
  extends: .python:publish-pypi
  rules:
    - if: $CI_COMMIT_TAG
  needs: [build]
```

## ⚙️ Configuration Reference

### Global Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CI_REGISTRY` | Auto | Container registry URL |
| `CI_REGISTRY_USER` | Auto | Registry username |
| `CI_REGISTRY_PASSWORD` | Auto | Registry password |
| `CI_COMMIT_SHORT_SHA` | Auto | Short commit SHA |
| `CI_COMMIT_TAG` | Auto | Git tag (if tagged) |

### Docker Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DOCKER_REGISTRY_URL` | `$CI_REGISTRY` | Docker registry URL |
| `DOCKER_IMAGE_NAME` | Project slug | Image name |
| `DOCKERFILE_PATH` | `Dockerfile` | Dockerfile location |
| `DOCKER_SCAN` | `true` | Enable Trivy scan |

### Kubernetes Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `KUBE_CONTEXT` | - | Kubernetes context name |
| `KUBE_CONFIG` | - | Base64 encoded kubeconfig |
| `HELM_RELEASE_NAME` | Project slug | Helm release name |
| `HELM_NAMESPACE` | `default` | Kubernetes namespace |
| `HELM_VALUES_FILE` | `helm/values.yaml` | Helm values file |

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `TF_VERSION` | `1.6.0` | Terraform version |
| `TF_BACKEND_BUCKET` | - | S3 bucket for state |
| `TF_BACKEND_KEY` | - | State file path |
| `TF_AUTO_APPROVE` | `false` | Auto-approve apply |
| `TF_VAR_FILE` | `terraform.tfvars` | Variables file |

### Security Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SECURITY_SCAN_SEVERITY` | `HIGH,CRITICAL` | Fail threshold |
| `SECURITY_SCAN_EXIT_CODE` | `1` | Exit code on failure |
| `SONAR_HOST_URL` | - | SonarQube URL |
| `SONAR_TOKEN` | - | SonarQube token |

## 🔒 Security Considerations

### Required CI/CD Variables

Set these in GitLab **Settings > CI/CD > Variables**:

```bash
# Kubernetes
KUBE_CONFIG_PROD          # Base64 encoded kubeconfig
KUBE_CONTEXT_PROD         # Production context name

# Terraform
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
TF_BACKEND_BUCKET

# Container Registry (auto-set in GitLab)
CI_REGISTRY_USER
CI_REGISTRY_PASSWORD

# Security Tools
SONAR_TOKEN              # SonarQube authentication
NPM_TOKEN                # npm publish token
PYPI_PASSWORD            # PyPI authentication
```

### Best Practices

1. **Protect production variables**: Mark as `Protected` and `Masked`
2. **Use OIDC for AWS**: Avoid long-lived credentials
3. **Scan on merge requests**: Catch issues before merge
4. **Require manual approval**: For production deployments
5. **Limit job permissions**: Use minimal required scopes

## 💡 Best Practices

### Pipeline Efficiency

```yaml
# Use needs for parallel execution
test:
  needs: []  # Run immediately, don't wait

deploy:
  needs: [build, test]  # Only wait for these
```

### Caching

```yaml
# Cache dependencies
cache:
  key: "${CI_COMMIT_REF_SLUG}-deps"
  paths:
    - node_modules/
    - .npm/
```

### Rules vs Only/Except

```yaml
# Use rules (more flexible)
rules:
  - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  - if: $CI_COMMIT_TAG
```

## 🛠️ Troubleshooting

### Job Fails with "Permission Denied"

**Solution**: Check CI/CD variable permissions and protected branch settings.

### Docker Build Fails

**Solution**: Ensure Docker-in-Docker service is configured:
```yaml
services:
  - docker:24-dind
```

### Kubernetes Deployment Fails

**Solution**: Verify kubeconfig is base64 encoded:
```bash
kubectl config view --raw --minify | base64 -w 0
```

### Terraform State Lock

**Solution**: Force unlock if needed:
```bash
terraform force-unlock <LOCK_ID>
```

## 🤝 Contributing

1. Fork the repository
2. Create a template branch (`git checkout -b template/my-template`)
3. Add your template with documentation
4. Submit a Pull Request

### Template Structure

```
templates/
├── category/
│   ├── template-name.yml    # Main template
│   └── README.md            # Template-specific docs
```

### Template Guidelines

- Use meaningful job names
- Include `rules` for when to run
- Add `allow_failure: true` for optional jobs
- Document all variables
- Include security scanning where applicable

## 📄 License

MIT License - see [LICENSE](LICENSE) file.

## 👤 Author

**Varisha Karim P MD**
- Lead Cloud & DevOps Engineer
- Certifications: AWS SAA, GCP ACE, Terraform Associate, KCSA
- LinkedIn: [varisha-karim-cloud-devops](https://linkedin.com/in/varisha-karim-cloud-devops)

## 🔗 Related Resources

- [GitLab CI Documentation](https://docs.gitlab.com/ee/ci/)
- [Terraform GitLab Provider](https://registry.terraform.io/providers/hashicorp/gitlab)
- [AWS EKS GitLab Integration](https://docs.gitlab.com/ee/user/clusters/eks.html)

---

<div align="center">

**Found this useful?** ⭐ Star this repository!

**Need help?** [Open an issue](https://github.com/varisha256/gitlab-ci-templates/issues)

</div>
