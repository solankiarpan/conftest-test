# OPA/Conftest Quick Reference Guide

## Common Policy Patterns

### 1. Check if a resource exists
```rego
deny contains msg if {
    some resource_name, resource in input.resource.aws_s3_bucket
    # resource exists, now check conditions
}
```

### 2. Check for missing attributes
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not bucket.versioning_enabled
    msg := sprintf("Bucket '%s' needs versioning", [bucket_name])
}
```

### 3. Check tag values
```rego
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.tags.Environment
    msg := sprintf("Instance '%s' missing Environment tag", [instance_name])
}
```

### 4. Check if value is in a list
```rego
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.instance_type in ["t2.micro", "t3.micro"]
    msg := sprintf("Instance '%s' uses unapproved type", [instance_name])
}
```

### 5. Check nested arrays (ingress/egress rules)
```rego
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress
    "0.0.0.0/0" in ingress.cidr_blocks
    msg := sprintf("Security group '%s' too permissive", [sg_name])
}
```

### 6. Check multiple conditions (AND)
```rego
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    instance.tags.Environment == "production"  # condition 1
    not instance.monitoring                     # condition 2
    msg := "Production instance needs monitoring"
}
```

### 7. Check for any condition (OR)
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    bucket.acl in ["public-read", "public-read-write"]
    msg := sprintf("Bucket '%s' has public ACL", [bucket_name])
}
```

### 8. Regular expressions
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not regex.match("^[a-z0-9-]+$", bucket.bucket)
    msg := sprintf("Bucket name '%s' invalid format", [bucket.bucket])
}
```

### 9. Count resources
```rego
deny contains msg if {
    count(input.resource.aws_instance) > 10
    msg := "Too many EC2 instances (max 10)"
}
```

### 10. Check related resources
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not input.resource.aws_s3_bucket_public_access_block[bucket_name]
    msg := sprintf("Bucket '%s' needs public access block", [bucket_name])
}
```

## Common Mistakes to Avoid

### ❌ DON'T use underscore wildcards
```rego
# WRONG - causes "unsafe var" error
deny contains msg if {
    resource := input.resource.aws_s3_bucket[_]
    not resource.tags
}
```

### ✅ DO use named variables
```rego
# CORRECT
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not bucket.tags
}
```

### ❌ DON'T forget to handle missing attributes
```rego
# WRONG - will fail if ingress is undefined
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    sg.ingress[0].cidr_blocks[0] == "0.0.0.0/0"
}
```

### ✅ DO use safe traversal
```rego
# CORRECT
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress
    "0.0.0.0/0" in ingress.cidr_blocks
}
```

## Terraform JSON Structure

When you convert a Terraform plan to JSON, the structure looks like:

```json
{
  "resource": {
    "aws_s3_bucket": {
      "my_bucket": {
        "bucket": "my-bucket-name",
        "tags": {
          "Environment": "prod"
        }
      }
    },
    "aws_instance": {
      "web": {
        "ami": "ami-12345",
        "instance_type": "t2.micro",
        "tags": {
          "Name": "web-server"
        }
      }
    }
  }
}
```

Access it in policies:
```rego
# Get all S3 buckets
input.resource.aws_s3_bucket

# Get specific bucket
input.resource.aws_s3_bucket.my_bucket

# Get bucket name
input.resource.aws_s3_bucket.my_bucket.bucket
```

## Testing Policies

### Test a single policy file
```bash
conftest test tfplan.json --policy policy/terraform.rego
```

### Test with multiple policy directories
```bash
conftest test tfplan.json --policy policy/ --policy security/
```

### Show only failures
```bash
conftest test tfplan.json --fail-on-warn
```

### Debug mode
```bash
conftest test tfplan.json --trace
```

### Output as JSON
```bash
conftest test tfplan.json --output json
```

### Verify policies compile
```bash
conftest verify
```

## Useful Functions

### String operations
```rego
# String concatenation
msg := sprintf("Bucket %s is invalid", [bucket_name])

# Check if string contains
contains(bucket.bucket, "prod")

# String length
count(bucket.description) > 10
```

### List operations
```rego
# Check if item in list
"t2.micro" in approved_types

# Count items
count(sg.ingress) > 5

# All items match condition
every rule in sg.ingress { rule.protocol == "tcp" }
```

### Regex
```rego
# Match pattern
regex.match("^prod-.*", bucket.bucket)

# Find matches
regex.find_n("[0-9]+", bucket.bucket, -1)
```

## Policy Organization Tips

### Use meaningful package names
```rego
package terraform.aws.security
package terraform.aws.cost
package terraform.compliance.pci
```

### Separate concerns
- `security.rego` - Security policies
- `cost.rego` - Cost optimization
- `compliance.rego` - Regulatory compliance
- `naming.rego` - Naming conventions
- `tagging.rego` - Tagging standards

### Use helper functions
```rego
# Define once, use many times
has_tag(resource, key) if {
    resource.tags[key]
}

is_production(resource) if {
    has_tag(resource, "Environment")
    resource.tags.Environment == "production"
}
```

## Example: Complete Policy

```rego
package main

import rego.v1

# Helper: Check if resource is production
is_production(resource) if {
    resource.tags.Environment == "production"
}

# Policy: Production S3 buckets must be encrypted
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    is_production(bucket)
    not input.resource.aws_s3_bucket_server_side_encryption_configuration[bucket_name]
    msg := sprintf("🔒 Production S3 bucket '%s' requires encryption", [bucket_name])
}

# Policy: Warn on cost-inefficient instances
warn contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not is_production(instance)
    instance.instance_type in ["m5.8xlarge", "m5.16xlarge"]
    msg := sprintf("💰 Non-production instance '%s' uses expensive type", [instance_name])
}
```

## Resources

- [OPA Documentation](https://www.openpolicyagent.org/docs/latest/)
- [Rego Playground](https://play.openpolicyagent.org/)
- [Conftest Examples](https://github.com/open-policy-agent/conftest/tree/master/examples)
- [Terraform JSON Format](https://www.terraform.io/internals/json-format)
