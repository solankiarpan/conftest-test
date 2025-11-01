# Expected Output & Troubleshooting

## Understanding Your Output

### What You Got
```
23 tests, 23 passed, 0 warnings, 0 failures, 0 exceptions
```

### What You Should Get
```
FAIL - main.tf - main - ❌ MISSING NAME TAG: S3 bucket 'public_bucket' must have a 'Name' tag
FAIL - main.tf - main - 🚨 SECURITY RISK: Security group 'allow_all' allows ALL inbound traffic
FAIL - main.tf - main - 🏷️  MISSING ENVIRONMENT TAG: aws_instance 'web' must have 'Environment' tag

3 tests, 0 passed, 0 warnings, 3 failures, 0 exceptions
```

## Why You're Not Seeing Violations

### Root Cause
When testing with `terraform plan`, if Terraform cannot generate a proper plan (due to missing provider configuration or mock credentials), the JSON output may be empty or incomplete. Conftest then has nothing to test, so all tests "pass" by default.

### The Problem with test.sh
The original `test.sh` script runs:
```bash
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json
```

**Issue**: Without proper AWS credentials or a configured backend, Terraform's plan may be incomplete.

## Solutions

### ✅ Solution 1: Test HCL Files Directly (Simpler)

This is the **recommended approach for demos** because it doesn't require Terraform plan:

```bash
chmod +x test-simple.sh
./test-simple.sh
```

**Expected Output:**
```
🔍 Testing Terraform files directly with Conftest...

===== CONFTEST RESULTS =====
FAIL - main.tf - main - ❌ MISSING NAME TAG: S3 bucket 'public_bucket' 
must have a 'Name' tag for resource identification

FAIL - main.tf - main - 🚨 SECURITY RISK: Security group 'allow_all' 
allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict 
access to specific ports and IPs.

FAIL - main.tf - main - 🏷️  MISSING ENVIRONMENT TAG: aws_instance 'web' 
must have 'Environment' tag (e.g., dev, staging, prod)

3 tests, 0 passed, 0 warnings, 3 failures, 0 exceptions
=============================
```

**Command:**
```bash
conftest test main.tf --parser=hcl2
```

### ✅ Solution 2: Test with Terraform Plan (Production Way)

This is the **recommended approach for CI/CD** because it tests the actual execution plan:

**Step 1: Update main.tf with provider config** (already done)

**Step 2: Run commands:**
```bash
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json
```

**Note**: The updated main.tf now includes mock AWS credentials for demo purposes.

### ✅ Solution 3: Test a Sample JSON Plan

Create a sample plan file to test policies:

```bash
# Create a sample tfplan.json with violations
cat > tfplan.json << 'EOF'
{
  "resource": {
    "aws_s3_bucket": {
      "public_bucket": {
        "bucket": "my-public-bucket",
        "tags": {
          "Environment": "prod"
        }
      },
      "example": {
        "bucket": "my-test-bucket",
        "tags": {
          "Environment": "dev",
          "Name": "My bucket"
        }
      }
    },
    "aws_instance": {
      "web": {
        "ami": "ami-0c55b159cbfafe1f0",
        "instance_type": "t2.micro",
        "tags": {
          "Name": "web-server"
        }
      }
    },
    "aws_security_group": {
      "allow_all": {
        "name": "allow_all",
        "description": "Allow all inbound traffic",
        "ingress": [
          {
            "from_port": 0,
            "to_port": 0,
            "protocol": "-1",
            "cidr_blocks": ["0.0.0.0/0"]
          }
        ],
        "tags": {
          "Name": "allow_all",
          "Environment": "dev"
        }
      }
    }
  }
}
EOF

# Test it
conftest test tfplan.json
```

## Comparison of Testing Methods

| Method | Pros | Cons | Best For |
|--------|------|------|----------|
| **Test HCL** (`conftest test main.tf --parser=hcl2`) | ✅ Simple<br>✅ No Terraform needed<br>✅ Fast | ❌ Less accurate<br>❌ Misses computed values | Demos, quick checks |
| **Test Plan JSON** (`conftest test tfplan.json`) | ✅ Accurate<br>✅ Tests actual plan<br>✅ Production-ready | ❌ Needs Terraform<br>❌ Requires credentials/mock | CI/CD, production |
| **Test Sample JSON** (`conftest test sample.json`) | ✅ Quick testing<br>✅ No dependencies | ❌ Manual creation<br>❌ May not match reality | Policy development |

## Quick Commands Reference

### Test HCL Directly (Recommended for Demo)
```bash
# Test all .tf files
conftest test *.tf --parser=hcl2

# Test specific file
conftest test main.tf --parser=hcl2

# Show all results (including passes)
conftest test main.tf --parser=hcl2 --all-namespaces

# Debug mode
conftest test main.tf --parser=hcl2 --trace
```

### Test with Terraform Plan (Recommended for Production)
```bash
# Full workflow
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json

# One-liner
terraform init && terraform plan -out=tfplan.binary && \
  terraform show -json tfplan.binary | conftest test -
```

### Verify Policies
```bash
# Check if policies compile correctly
conftest verify

# Verify with trace
conftest verify --trace
```

## Debugging "All Tests Pass"

If you see all tests passing when you expect failures:

### 1. Check if policies are being loaded
```bash
conftest test tfplan.json --trace
```

Look for lines like:
```
Loading policy from policy/terraform.rego
```

### 2. Verify the input data
```bash
# For JSON plans
cat tfplan.json | jq '.resource'

# For HCL
conftest test main.tf --parser=hcl2 --trace
```

### 3. Check policy syntax
```bash
conftest verify
```

### 4. Test with a known violation
Create a simple test file:
```hcl
# test-violation.tf
resource "aws_s3_bucket" "bad" {
  bucket = "test"
  # Missing Name tag - should fail!
  tags = {
    Environment = "dev"
  }
}
```

```bash
conftest test test-violation.tf --parser=hcl2
```

### 5. Ensure policies are in the right location
```bash
ls -la policy/
# Should show: terraform.rego and advanced_terraform.rego
```

## Expected Violations in main.tf

The sample `main.tf` has these intentional violations:

| Resource | Violation | Policy Rule |
|----------|-----------|-------------|
| `aws_s3_bucket.public_bucket` | Missing Name tag | ❌ S3 buckets must have Name tag |
| `aws_instance.web` | Missing Environment tag | 🏷️ All resources need Environment tag |
| `aws_security_group.allow_all` | Allows all traffic from 0.0.0.0/0 | 🚨 Security groups cannot allow all traffic |

## What "23 tests passed" Really Means

When Conftest says "23 tests passed," it means:
- 23 policy rules were evaluated
- None of them found violations

**This happens when:**
1. The input data is empty or incomplete
2. The policies don't match the input structure
3. The resources in the input actually comply with all policies

## Recommended Testing Workflow

```bash
# 1. Quick check (no Terraform needed)
conftest test main.tf --parser=hcl2

# 2. Full check (with Terraform)
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json

# 3. Verify policies compile
conftest verify

# 4. Debug if needed
conftest test main.tf --parser=hcl2 --trace
```

## Summary

**For quick demos and testing:** Use `test-simple.sh` or `conftest test main.tf --parser=hcl2`

**For production CI/CD:** Use the full Terraform plan workflow with `conftest test tfplan.json`

**If all tests pass unexpectedly:** The input data is likely empty or doesn't match the policy structure. Use `--trace` to debug.
