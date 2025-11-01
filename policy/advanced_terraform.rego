package main

import rego.v1

# ============================================
# HELPER FUNCTIONS
# ============================================

# Check if a resource has a specific tag
has_tag(resource, tag_key) if {
    resource.tags[tag_key]
}

# ============================================
# CRITICAL SECURITY VIOLATIONS (deny)
# ============================================

# POLICY: S3 buckets must have encryption enabled
# WHY: Unencrypted data at rest violates security compliance (PCI-DSS, HIPAA, SOC2)
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not input.resource.aws_s3_bucket_server_side_encryption_configuration[bucket_name]
    msg := sprintf("🔒 ENCRYPTION REQUIRED: S3 bucket '%s' must enable server-side encryption for data protection", [bucket_name])
}

# POLICY: S3 buckets must not have public ACLs
# WHY: Public buckets can lead to data breaches and are a common misconfiguration
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    bucket.acl in ["public-read", "public-read-write"]
    msg := sprintf("🚨 PUBLIC ACCESS: S3 bucket '%s' has public ACL '%s'. This exposes your data to the internet!", [bucket_name, bucket.acl])
}

# POLICY: SSH must not be open to the internet
# WHY: Open SSH ports are the #1 attack vector for brute force attacks
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress
    ingress.from_port == 22
    ingress.to_port == 22
    "0.0.0.0/0" in ingress.cidr_blocks
    msg := sprintf("🚨 CRITICAL: Security group '%s' has SSH (port 22) open to the internet. Restrict to specific IPs or use a bastion host.", [sg_name])
}

# POLICY: RDP must not be open to the internet
# WHY: Open RDP ports are frequently targeted by ransomware attacks
deny contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some ingress in sg.ingress
    ingress.from_port == 3389
    ingress.to_port == 3389
    "0.0.0.0/0" in ingress.cidr_blocks
    msg := sprintf("🚨 CRITICAL: Security group '%s' has RDP (port 3389) open to the internet. This is a major security risk!", [sg_name])
}

# POLICY: RDS instances must have encryption enabled
# WHY: Database encryption is required for compliance (GDPR, HIPAA, PCI-DSS)
deny contains msg if {
    some db_name, db in input.resource.aws_db_instance
    not db.storage_encrypted
    msg := sprintf("🔒 DATABASE ENCRYPTION: RDS instance '%s' must enable storage encryption for compliance", [db_name])
}

# POLICY: EC2 instances must have detailed monitoring
# WHY: Detailed monitoring provides 1-minute metrics for better troubleshooting
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.monitoring
    msg := sprintf("📊 MONITORING: EC2 instance '%s' should enable detailed monitoring for better observability", [instance_name])
}

# POLICY: EC2 instances must use IMDSv2
# WHY: IMDSv1 is vulnerable to SSRF attacks; IMDSv2 provides session-based authentication
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not instance.metadata_options
    msg := sprintf("🔐 IMDS SECURITY: EC2 instance '%s' must configure metadata_options to require IMDSv2 (prevents SSRF attacks)", [instance_name])
}

deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    instance.metadata_options
    instance.metadata_options.http_tokens != "required"
    msg := sprintf("🔐 IMDS SECURITY: EC2 instance '%s' must set http_tokens='required' to enforce IMDSv2", [instance_name])
}

# ============================================
# COMPLIANCE RULES (deny)
# ============================================

# POLICY: Production resources must use approved instance types
# WHY: Standardized instance types ensure cost control and performance consistency
deny contains msg if {
    some instance_name, instance in input.resource.aws_instance
    has_tag(instance, "Environment")
    instance.tags.Environment == "production"
    not instance.instance_type in ["t3.medium", "t3.large", "m5.large", "m5.xlarge"]
    msg := sprintf("⚙️  PRODUCTION STANDARD: EC2 instance '%s' (production) must use approved types: t3.medium, t3.large, m5.large, or m5.xlarge", [instance_name])
}

# POLICY: Production databases must have adequate backup retention
# WHY: 7-day retention meets most compliance requirements and disaster recovery needs
deny contains msg if {
    some db_name, db in input.resource.aws_db_instance
    has_tag(db, "Environment")
    db.tags.Environment == "production"
    db.backup_retention_period < 7
    msg := sprintf("💾 BACKUP POLICY: Production RDS '%s' needs minimum 7-day backup retention (currently: %d days)", [db_name, db.backup_retention_period])
}

# POLICY: Production resources must have CostCenter tag
# WHY: Cost allocation tags enable accurate chargeback and budget tracking
deny contains msg if {
    some resource_type, resources in input.resource
    some resource_name, resource in resources
    has_tag(resource, "Environment")
    resource.tags.Environment == "production"
    not has_tag(resource, "CostCenter")
    msg := sprintf("💰 COST TRACKING: Production %s '%s' requires 'CostCenter' tag for billing allocation", [resource_type, resource_name])
}

# ============================================
# BEST PRACTICE WARNINGS (warn)
# ============================================

# POLICY: Resources should have an Owner tag
# WHY: Owner tags help identify who to contact for resource questions
warn contains msg if {
    some resource_type, resources in input.resource
    some resource_name, resource in resources
    not has_tag(resource, "Owner")
    msg := sprintf("👤 BEST PRACTICE: %s '%s' should have 'Owner' tag (email or team name)", [resource_type, resource_name])
}

# POLICY: S3 buckets should have versioning enabled
# WHY: Versioning protects against accidental deletion and ransomware
warn contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    not input.resource.aws_s3_bucket_versioning[bucket_name]
    msg := sprintf("📦 DATA PROTECTION: S3 bucket '%s' should enable versioning to prevent accidental data loss", [bucket_name])
}

# POLICY: EC2 instances should have backup tags
# WHY: Backup tags are used by automated backup solutions (AWS Backup, etc.)
warn contains msg if {
    some instance_name, instance in input.resource.aws_instance
    not has_tag(instance, "Backup")
    msg := sprintf("💾 BACKUP TAG: EC2 instance '%s' should have 'Backup' tag (e.g., 'daily', 'weekly') for automated backups", [instance_name])
}

# POLICY: RDS should not be publicly accessible
# WHY: Public databases increase attack surface and risk of data breach
warn contains msg if {
    some db_name, db in input.resource.aws_db_instance
    db.publicly_accessible == true
    msg := sprintf("🌐 NETWORK SECURITY: RDS instance '%s' is publicly accessible. Consider using private subnet with VPN/bastion access", [db_name])
}

# POLICY: Security groups should limit egress traffic
# WHY: Overly permissive egress rules can allow data exfiltration
warn contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    some egress in sg.egress
    "0.0.0.0/0" in egress.cidr_blocks
    egress.protocol == "-1"
    msg := sprintf("🔓 EGRESS CONTROL: Security group '%s' allows all outbound traffic. Consider restricting to specific destinations", [sg_name])
}

# POLICY: Resources should have meaningful descriptions
# WHY: Descriptions help with understanding resource purpose during audits
warn contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    not sg.description
    msg := sprintf("📝 DOCUMENTATION: Security group '%s' should have a description explaining its purpose", [sg_name])
}

warn contains msg if {
    some sg_name, sg in input.resource.aws_security_group
    sg.description
    count(sg.description) < 10
    msg := sprintf("📝 DOCUMENTATION: Security group '%s' has a very short description. Provide more detail about its purpose", [sg_name])
}
