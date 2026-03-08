# Contributing to GitLab CI Templates

Thank you for your interest in contributing! This document provides guidelines for contributing templates.

## 📋 How to Contribute

### 1. Create Your Template

Follow the structure:

```
templates/
└── category/
    └── your-template.yml
```

### 2. Template Requirements

- ✅ Use YAML anchors for reusability (`.job_name:`)
- ✅ Include `rules` to control when jobs run
- ✅ Document all variables with comments
- ✅ Add security scanning where applicable
- ✅ Test your template in a real project

### 3. Add Documentation

Update the main README.md with:
- Template description
- Usage example
- Configuration variables

### 4. Submit Pull Request

- Use descriptive commit messages
- Link to any related issues
- Include testing evidence

## 📝 Template Style Guide

### Naming Conventions

```yaml
# Use descriptive job names
build:docker        # ✅ Good
build               # ❌ Too generic

# Use colon separator for related jobs
k8s:deploy
k8s:deploy:canary
k8s:rollback
```

### Job Structure

```yaml
job-name:
  image: <docker-image>
  stage: <stage-name>
  variables:
    VAR_NAME: "default-value"
  before_script:
    - setup-commands
  script:
    - main-commands
  artifacts:
    paths:
      - output-files
    expire_in: 30 days
  rules:
    - if: <condition>
  tags:
    - runner-tag
```

### Variables

```yaml
# Always provide defaults
variables:
  IMAGE_NAME: "${CI_PROJECT_PATH_SLUG}"  # Uses GitLab CI variable
  CUSTOM_VAR: "default-value"            # Custom default
```

### Rules

```yaml
# Common patterns
rules:
  # Run on merge requests
  - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  
  # Run on default branch
  - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
  
  # Run on tags
  - if: $CI_COMMIT_TAG
  
  # Manual approval
  - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
    when: manual
```

## 🧪 Testing Your Template

### 1. Local Validation

```bash
# Validate YAML syntax
./scripts/validate-templates.sh

# Or use yamllint directly
yamllint templates/your-template.yml
```

### 2. Test in GitLab

1. Create a test project
2. Add your template
3. Create a pipeline
4. Verify all jobs work as expected

### 3. Test Different Scenarios

- [ ] Merge request pipeline
- [ ] Branch pipeline
- [ ] Tag pipeline
- [ ] Manual jobs
- [ ] Failed job recovery

## 📖 Documentation Template

```markdown
### Template Name

**Description**: What does this template do?

**Use Case**: When should you use this?

**Variables**:

| Variable | Default | Description |
|----------|---------|-------------|
| `VAR` | `value` | Description |

**Example**:

```yaml
include:
  - local: 'templates/category/template.yml'

variables:
  VAR: "custom-value"
```
```
```

## 🚫 What Not to Include

- ❌ Hardcoded credentials or secrets
- ❌ Company-specific configurations
- ❌ Proprietary tool references
- ❌ Outdated syntax (use `rules` not `only/except`)
- ❌ Jobs without `rules`

## 🔒 Security Guidelines

1. **Never include secrets** in templates
2. **Use GitLab CI variables** for sensitive data
3. **Enable security scanning** where applicable
4. **Document required permissions**

## 📝 Code Review Checklist

- [ ] YAML syntax is valid
- [ ] Job names are descriptive
- [ ] Variables have defaults
- [ ] Rules are properly configured
- [ ] Security scanning included
- [ ] Documentation is complete
- [ ] Examples are tested

## 🎯 Template Categories

We're looking for templates in:

- **Build Tools**: Maven, Gradle, MSBuild
- **Languages**: Rust, Java, .NET, PHP, Ruby
- **Cloud**: AWS SAM, Azure Bicep, GCP Deployment Manager
- **Testing**: Load testing, Performance testing
- **Deployment**: ECS, Lambda, Cloud Run, App Service
- **Monitoring**: Prometheus, Datadog, New Relic

## 💡 Ideas for Contributions

1. **Multi-cloud deployment** templates
2. **Database migration** jobs
3. **API testing** templates
4. **Chaos engineering** integration
5. **Compliance checking** pipelines

## 🙏 Thank You!

Your contributions help the community build better CI/CD pipelines!

---

**Questions?** Open an issue or reach out to the maintainers.
