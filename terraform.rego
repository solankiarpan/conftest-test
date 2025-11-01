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

# POLICY: EC2 instances should use cost-efficient instance types
# WHY: Non-approved instance types may incur unnecessary costs
warn contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.instance_type in ["t2.micro", "t3.micro", "t2.small", "t3.small"]
    msg := sprintf("💰 COST WARNING: EC2 instance '%s' uses '%s'. Consider using cost-efficient types: t2.micro, t3.micro, t2.small, or t3.small", [instance_name, instance.instance_type])
}

# POLICY: All resources must have an Environment tag
# WHY: Environment tags (dev/staging/prod) are required for resource organization and cost allocation
deny contains msg if {
    some resource_type, resources in input.resource
    some resource_name, resource in resources
    not resource.tags.Environment
    msg := sprintf("🏷️  MISSING ENVIRONMENT TAG: %s '%s' must have 'Environment' tag (e.g., dev, staging, prod)", [resource_type, resource_name])
}

# POLICY: S3 bucket names must follow naming conventions
# WHY: Consistent naming helps with automation and prevents DNS issues
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not regex.match("^[a-z0-9][a-z0-9-]*[a-z0-9]$", bucket.bucket)
    msg := sprintf("📝 NAMING VIOLATION: S3 bucket '%s' must use lowercase letters, numbers, and hyphens only (no underscores, no uppercase)", [bucket.bucket])
}
