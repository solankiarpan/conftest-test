# Common OPA Errors and Fixes

## Error 1: rego_unsafe_var_error with underscore wildcard

### ❌ BEFORE (Causes Error)
```rego
deny contains msg if {
    some resource in input.resource.aws_s3_bucket
    not resource[_].tags.Name  # ← rego_unsafe_var_error: var _ is unsafe
    msg := sprintf("S3 bucket '%s' is missing 'Name' tag", [resource[_].bucket])
}
```

**Error Message:**
```
policy/terraform.rego:8: rego_unsafe_var_error: var _ is unsafe
```

### ✅ AFTER (Fixed)
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not bucket.tags.Name  # ← Direct access, no wildcards
    msg := sprintf("❌ MISSING NAME TAG: S3 bucket '%s' must have a 'Name' tag", [bucket_name])
}
```

**Why it works:**
- Uses proper iteration with `some bucket_name, bucket in`
- No unsafe `_` wildcards
- Direct access to properties via named variable `bucket`

---

## Error 2: Nested array access with wildcards

### ❌ BEFORE (Causes Error)
```rego
deny contains msg if {
    some sg in input.resource.aws_security_group
    some ingress in sg[_].ingress  # ← Unsafe variable
    ingress.cidr_blocks[_] == "0.0.0.0/0"  # ← Unsafe variable
    msg := sprintf("Security group '%s' allows all traffic", [sg[_].name])
}
```

### ✅ AFTER (Fixed)
```rego
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress  # ← Direct access
    "0.0.0.0/0" in ingress.cidr_blocks  # ← Use 'in' operator
    msg := sprintf("🚨 SECURITY RISK: Security group '%s' allows all traffic", [sg_name])
}
```

**Why it works:**
- Named iteration: `some sg_name, sg in`
- Direct property access: `sg.ingress` instead of `sg[_].ingress`
- Use `in` operator instead of array wildcard

---

## Error 3: Generic error messages

### ❌ BEFORE (Not Self-Explanatory)
```rego
deny contains msg if {
    some instance in input.resource.aws_instance
    not instance[_].instance_type in ["t2.micro", "t3.micro"]
    msg := sprintf("Instance '%s' uses wrong type", [instance[_].tags.Name])
}
```

**Output:**
```
FAIL - main.tf - main - Instance 'web' uses wrong type
```
**Problems:**
- Not clear WHY it's wrong
- No context on WHAT to fix
- No indication of severity

### ✅ AFTER (Self-Explanatory)
```rego
warn contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.instance_type in ["t2.micro", "t3.micro", "t2.small", "t3.small"]
    msg := sprintf("💰 COST WARNING: EC2 instance '%s' uses '%s'. Consider cost-efficient types: t2.micro, t3.micro, t2.small, t3.small", [instance_name, instance.instance_type])
}
```

**Output:**
```
WARN - main.tf - main - 💰 COST WARNING: EC2 instance 'web' uses 't2.large'. 
Consider cost-efficient types: t2.micro, t3.micro, t2.small, t3.small
```

**Improvements:**
- Icon 💰 shows it's about cost
- "COST WARNING" clarifies the issue type
- Shows current value 't2.large'
- Lists approved alternatives
- Explains WHY (cost-efficiency)

---

## Pattern Comparison Table

| Unsafe Pattern | Safe Pattern | Use Case |
|----------------|--------------|----------|
| `resource[_]` | `some name, resource in resources` | Iterate through resources |
| `list[_]` | `item in list` | Check if item exists in list |
| `sg[_].ingress` | `some ingress in sg.ingress` | Access nested arrays |
| `tags[_]` | `tags.KeyName` | Access specific tag |
| `resource[_].attr` | `resource.attr` | Direct property access |

---

## Message Quality Comparison

### Basic Messages (Before)
```
FAIL - S3 bucket 'example' is missing required 'Name' tag
FAIL - Security group 'sg-1' allows all traffic
FAIL - Instance 'web' does not have monitoring
```

### Improved Messages (After)
```
FAIL - ❌ MISSING NAME TAG: S3 bucket 'example' must have a 'Name' tag for resource identification
FAIL - 🚨 SECURITY RISK: Security group 'sg-1' allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict access to specific ports and IPs.
FAIL - 📊 MONITORING: EC2 instance 'web' should enable detailed monitoring for better observability
```

**Key Improvements:**
1. **Icons** - Visual severity indicators
2. **Category Labels** - Clear issue classification
3. **Context** - Explains WHY it matters
4. **Action Items** - Tells you WHAT to do
5. **Specific Details** - Shows current problematic values

---

## Complete Working Example

### File: policy/terraform.rego (Fixed)

```rego
package main

import rego.v1

# POLICY: S3 buckets must have a Name tag
# WHY: Name tags help identify resources and are required for inventory management
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not bucket.tags.Name
    msg := sprintf("❌ MISSING NAME TAG: S3 bucket '%s' must have a 'Name' tag for resource identification", [bucket_name])
}

# POLICY: Security groups must not allow unrestricted access
# WHY: Allowing all traffic from 0.0.0.0/0 creates security vulnerabilities
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress
    "0.0.0.0/0" in ingress.cidr_blocks
    ingress.from_port == 0
    ingress.protocol == "-1"
    msg := sprintf("🚨 SECURITY RISK: Security group '%s' allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict access to specific ports and IPs.", [sg_name])
}

# POLICY: All resources must have an Environment tag
# WHY: Environment tags (dev/staging/prod) are required for resource organization and cost allocation
deny contains msg if {
    some resource_type, resources in input.resource
    some resource_name, resource in resources
    not resource.tags.Environment
    msg := sprintf("🏷️  MISSING ENVIRONMENT TAG: %s '%s' must have 'Environment' tag (e.g., dev, staging, prod)", [resource_type, resource_name])
}
```

---

## Testing Your Fixes

### 1. Verify policies compile
```bash
conftest verify
```

### 2. Test against Terraform
```bash
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json
```

### 3. Debug with trace
```bash
conftest test tfplan.json --trace
```

---

## Quick Fix Checklist

When you see `rego_unsafe_var_error`:

- [ ] Replace `resource[_]` with `some name, resource in resources`
- [ ] Replace `list[_]` with `item in list`
- [ ] Remove all `_` wildcards in property access
- [ ] Use direct property access instead of `resource[_].property`
- [ ] Test with `conftest verify` before running full test

When improving messages:

- [ ] Add icon (🚨 🔒 🏷️ 💰 📝 etc.)
- [ ] Add category label (e.g., "SECURITY RISK")
- [ ] Explain WHY it matters
- [ ] Show current problematic value
- [ ] Suggest HOW to fix it
- [ ] Use sentence case, not SCREAMING_SNAKE_CASE
