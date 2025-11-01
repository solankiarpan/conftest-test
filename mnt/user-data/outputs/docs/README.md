# Terraform Conftest OPA Policy Example

This example demonstrates how to use Conftest with OPA policies to validate Terraform configurations.

## Prerequisites

1. Install Conftest:
   ```bash
   # macOS
   brew install conftest
   
   # Linux
   wget https://github.com/open-policy-agent/conftest/releases/download/v0.49.1/conftest_0.49.1_Linux_x86_64.tar.gz
   tar xzf conftest_0.49.1_Linux_x86_64.tar.gz
   sudo mv conftest /usr/local/bin/
   ```

2. Install Terraform (if not already installed):
   ```bash
   # macOS
   brew install terraform
   ```

## Project Structure

```
.
├── main.tf                    # Terraform configuration
├── policy/
│   └── terraform.rego         # OPA policy rules
└── README.md
```

## Policy Rules

The `terraform.rego` file contains the following rules:

1. **Deny**: S3 buckets without a 'Name' tag
2. **Deny**: Security groups that allow all inbound traffic (0.0.0.0/0)
3. **Warn**: EC2 instances using non-cost-efficient instance types
4. **Deny**: Resources missing 'Environment' tag
5. **Deny**: S3 bucket names that don't follow naming conventions

## Usage

### Step 1: Generate Terraform Plan

First, initialize and generate a Terraform plan in JSON format:

```bash
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
```

### Step 2: Run Conftest

Test the Terraform plan against your policies:

```bash
conftest test tfplan.json
```

### Alternative: Test Terraform files directly

You can also test the raw Terraform files (though JSON plan is recommended):

```bash
conftest test main.tf --parser=hcl2
```

## Expected Output

When you run `conftest test tfplan.json`, you should see output like:

```
FAIL - tfplan.json - main - ❌ MISSING NAME TAG: S3 bucket 'public_bucket' must have a 'Name' tag for resource identification
FAIL - tfplan.json - main - 🚨 SECURITY RISK: Security group 'allow_all' allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict access to specific ports and IPs.
FAIL - tfplan.json - main - 🏷️  MISSING ENVIRONMENT TAG: aws_instance 'web' must have 'Environment' tag (e.g., dev, staging, prod)

4 tests, 1 passed, 0 warnings, 3 failures, 0 exceptions
```

### Understanding the Output

Each failure includes:
- **Icon**: Visual indicator of the issue type (🚨 security, 🏷️ tagging, 💰 cost)
- **Category**: Issue type (e.g., SECURITY RISK, MISSING TAG)
- **Resource**: The specific resource that failed
- **Action**: What you need to do to fix it

## Error Messages Explained

The policies use clear, actionable error messages:

| Icon | Category | Meaning | Severity |
|------|----------|---------|----------|
| 🚨 | SECURITY RISK | Security vulnerability that needs immediate attention | Critical |
| 🔒 | ENCRYPTION | Data encryption is missing | Critical |
| 🏷️ | MISSING TAG | Required tag is absent | High |
| 💰 | COST WARNING | Resource may incur unnecessary costs | Medium |
| 📝 | NAMING VIOLATION | Naming convention not followed | Medium |
| 👤 | BEST PRACTICE | Recommended but not required | Low |

## Fixing Issues

To fix the issues found by Conftest:

1. Add 'Name' tag to all S3 buckets
2. Remove or restrict security group rules that allow 0.0.0.0/0
3. Add 'Environment' tag to all resources
4. Use approved instance types for EC2 instances

## Custom Policies

You can add more policies by editing `policy/terraform.rego`. OPA uses the Rego language.

### Example: Require specific regions

```rego
deny contains msg if {
    some provider in input.provider.aws
    not provider[_].region in ["us-east-1", "us-west-2"]
    msg := "AWS provider must use approved regions (us-east-1 or us-west-2)"
}
```

## CI/CD Integration

Add to your CI/CD pipeline:

```yaml
# GitHub Actions example
- name: Run Conftest
  run: |
    terraform init
    terraform plan -out=tfplan.binary
    terraform show -json tfplan.binary > tfplan.json
    conftest test tfplan.json --fail-on-warn
```

## Troubleshooting

### Error: "rego_unsafe_var_error: var _ is unsafe"

This error occurs when using the `_` wildcard incorrectly in Rego. Always use named variables:

❌ **Wrong:**
```rego
deny contains msg if {
    some resource in input.resource.aws_s3_bucket
    not resource[_].tags.Name  # Unsafe!
}
```

✅ **Correct:**
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not bucket.tags.Name  # Safe!
}
```

### Error: "No policies found"

Make sure your policies are in a `policy/` directory or specify the path:
```bash
conftest test tfplan.json --policy ./policy
```

### Error: "Failed to parse JSON"

Ensure you're generating the plan correctly:
```bash
# Generate binary plan
terraform plan -out=tfplan.binary

# Convert to JSON (not TXT!)
terraform show -json tfplan.binary > tfplan.json
```

### No violations shown but you expected some

1. Verify your Terraform plan was created successfully
2. Check that policies are using the correct resource types
3. Test with `--trace` flag for debugging:
   ```bash
   conftest test tfplan.json --trace
   ```

## Additional Resources

- [Conftest Documentation](https://www.conftest.dev/)
- [OPA Rego Language](https://www.openpolicyagent.org/docs/latest/policy-language/)
- [Terraform JSON Output](https://www.terraform.io/docs/internals/json-format.html)
