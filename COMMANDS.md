# Conftest Command Cheat Sheet

## Installation

```bash
# macOS
brew install conftest

# Linux (x86_64)
wget https://github.com/open-policy-agent/conftest/releases/download/v0.49.1/conftest_0.49.1_Linux_x86_64.tar.gz
tar xzf conftest_0.49.1_Linux_x86_64.tar.gz
sudo mv conftest /usr/local/bin/

# Verify installation
conftest --version
```

## Basic Workflow

```bash
# 1. Initialize Terraform
terraform init

# 2. Create plan
terraform plan -out=tfplan.binary

# 3. Convert to JSON
terraform show -json tfplan.binary > tfplan.json

# 4. Test with Conftest
conftest test tfplan.json
```

## Conftest Commands

### Test Files
```bash
# Test JSON plan
conftest test tfplan.json

# Test Terraform files directly
conftest test main.tf --parser=hcl2

# Test multiple files
conftest test *.tf --parser=hcl2

# Test with specific policy directory
conftest test tfplan.json --policy ./policy
conftest test tfplan.json --policy ./custom-policies
```

### Policy Management
```bash
# Verify policies compile
conftest verify

# Verify specific policy
conftest verify --policy policy/terraform.rego

# List all policies
find policy/ -name "*.rego"
```

### Output Formats
```bash
# Default output
conftest test tfplan.json

# JSON output
conftest test tfplan.json --output json

# Table format
conftest test tfplan.json --output table

# TAP format (Test Anything Protocol)
conftest test tfplan.json --output tap

# JUnit XML
conftest test tfplan.json --output junit

# GitHub format (for Actions)
conftest test tfplan.json --output github
```

### Filtering & Options
```bash
# Fail on warnings
conftest test tfplan.json --fail-on-warn

# Show all test results (including passes)
conftest test tfplan.json --all-namespaces

# Suppress exceptions
conftest test tfplan.json --suppress-exceptions

# Combine multiple policies
conftest test tfplan.json \
  --policy ./policy \
  --policy ./security-policies

# Test specific namespace
conftest test tfplan.json --namespace main
```

### Debugging
```bash
# Enable trace mode (verbose)
conftest test tfplan.json --trace

# Show detailed output
conftest test tfplan.json --output json | jq

# Debug policy compilation
conftest verify --trace
```

## Testing Specific Policies

```bash
# Test only deny rules
conftest test tfplan.json --namespace main.deny

# Test only warn rules
conftest test tfplan.json --namespace main.warn

# Test with multiple namespaces
conftest test tfplan.json \
  --namespace main.deny \
  --namespace main.warn
```

## CI/CD Integration

### GitHub Actions
```yaml
- name: Run Conftest
  run: |
    terraform init
    terraform plan -out=tfplan.binary
    terraform show -json tfplan.binary > tfplan.json
    conftest test tfplan.json --fail-on-warn
  
- name: Upload results
  if: always()
  run: |
    conftest test tfplan.json --output json > results.json
```

### GitLab CI
```yaml
conftest:
  stage: test
  script:
    - terraform init
    - terraform plan -out=tfplan.binary
    - terraform show -json tfplan.binary > tfplan.json
    - conftest test tfplan.json --output json
  artifacts:
    reports:
      junit: conftest-results.xml
```

### Jenkins
```groovy
stage('Conftest') {
    steps {
        sh 'terraform init'
        sh 'terraform plan -out=tfplan.binary'
        sh 'terraform show -json tfplan.binary > tfplan.json'
        sh 'conftest test tfplan.json'
    }
}
```

## File Parsers

```bash
# Terraform (HCL)
conftest test main.tf --parser=hcl2

# JSON
conftest test tfplan.json --parser=json

# YAML
conftest test kubernetes.yaml --parser=yaml

# TOML
conftest test config.toml --parser=toml

# Dockerfile
conftest test Dockerfile --parser=dockerfile

# INI
conftest test config.ini --parser=ini
```

## Policy Update Commands

```bash
# Pull policies from remote
conftest pull oci://registry.example.com/policies

# Push policies to registry
conftest push oci://registry.example.com/policies

# Download policy bundles
conftest pull https://example.com/policies.tar.gz
```

## Useful Combinations

```bash
# Quick check (no warnings)
conftest test tfplan.json --fail-on-warn -o table

# Comprehensive test
conftest test tfplan.json \
  --trace \
  --output json \
  --all-namespaces

# CI/CD friendly
conftest test tfplan.json \
  --fail-on-warn \
  --output github \
  --no-color

# Multiple policy directories
conftest test tfplan.json \
  --policy ./policy/security \
  --policy ./policy/cost \
  --policy ./policy/compliance
```

## Terraform-Specific Commands

```bash
# Test all .tf files
conftest test $(find . -name "*.tf") --parser=hcl2

# Test specific module
conftest test modules/vpc/*.tf --parser=hcl2

# Test with Terraform JSON
terraform show -json tfplan.binary | conftest test -

# Pipe directly (no file)
terraform plan -out=tfplan.binary && \
  terraform show -json tfplan.binary | \
  conftest test -
```

## Environment Variables

```bash
# Set policy path
export CONFTEST_POLICY=./policy

# Set parser
export CONFTEST_PARSER=json

# Set output format
export CONFTEST_OUTPUT=json

# Use in commands
conftest test tfplan.json
```

## Quick Troubleshooting

```bash
# Check if policies compile
conftest verify && echo "✓ Policies OK" || echo "✗ Syntax error"

# Validate JSON format
terraform show -json tfplan.binary | jq empty

# List all resources in plan
terraform show -json tfplan.binary | jq '.resource'

# Find specific resource type
terraform show -json tfplan.binary | jq '.resource.aws_s3_bucket'

# Pretty print plan
terraform show -json tfplan.binary | jq . > pretty-plan.json
```

## One-Liners

```bash
# Complete test in one line
terraform init && \
terraform plan -out=tfplan.binary && \
terraform show -json tfplan.binary | conftest test -

# Test and save results
conftest test tfplan.json --output json | \
  jq '.[] | select(.failures != null)' > failures.json

# Count violations
conftest test tfplan.json --output json | \
  jq '[.[] | .failures | length] | add'

# List failed resources
conftest test tfplan.json --output json | \
  jq -r '.[] | .failures[] | .msg'
```

## Common Flags Reference

| Flag | Description | Example |
|------|-------------|---------|
| `--policy` | Policy directory | `--policy ./policy` |
| `--namespace` | Specific namespace | `--namespace main` |
| `--output` | Output format | `--output json` |
| `--fail-on-warn` | Treat warnings as failures | `--fail-on-warn` |
| `--trace` | Enable debug output | `--trace` |
| `--parser` | File parser type | `--parser hcl2` |
| `--all-namespaces` | Show all results | `--all-namespaces` |
| `--no-color` | Disable colors | `--no-color` |
| `--update` | Update policy bundles | `--update` |
| `--data` | Additional data files | `--data ./data.json` |
