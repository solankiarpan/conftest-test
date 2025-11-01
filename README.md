# Terraform Conftest OPA Policy Example

Complete working example of using **Conftest** with **OPA (Open Policy Agent)** to validate Terraform configurations.

✅ **All unsafe variable errors fixed**  
✅ **Self-explanatory error messages with emojis**  
✅ **Production-ready policies**  
✅ **Comprehensive documentation**

## 🚀 Quick Start

### 1. Install Conftest

```bash
# macOS
brew install conftest

# Linux
wget https://github.com/open-policy-agent/conftest/releases/download/v0.49.1/conftest_0.49.1_Linux_x86_64.tar.gz
tar xzf conftest_0.49.1_Linux_x86_64.tar.gz
sudo mv conftest /usr/local/bin/
```

### 2. Run the Test

**Simple test (recommended for demo):**
```bash
chmod +x test-simple.sh
./test-simple.sh
```

**Full test (with Terraform plan):**
```bash
chmod +x test.sh
./test.sh
```

**Manual test:**
```bash
conftest test main.tf --parser=hcl2
```

### 3. Expected Output

```
FAIL - main.tf - main - ❌ MISSING NAME TAG: S3 bucket 'public_bucket' 
must have a 'Name' tag for resource identification

FAIL - main.tf - main - 🚨 SECURITY RISK: Security group 'allow_all' 
allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict 
access to specific ports and IPs.

FAIL - main.tf - main - 🏷️  MISSING ENVIRONMENT TAG: aws_instance 'web' 
must have 'Environment' tag (e.g., dev, staging, prod)

3 tests, 0 passed, 0 warnings, 3 failures, 0 exceptions
```

## 📁 Project Structure

```
terraform-conftest-example/
│
├── 📄 main.tf                     ← Terraform config (with violations)
├── 📄 test-simple.sh              ← Quick test script (HCL parser)
├── 📄 test.sh                     ← Full test script (Terraform plan)
│
├── 📁 policy/                     ← OPA Policies (Conftest default location)
│   ├── 📄 terraform.rego          ← Basic policies (5 rules)
│   └── 📄 advanced_terraform.rego ← Advanced policies (15+ rules)
│
└── 📁 docs/                       ← Documentation
    ├── 📄 INDEX.md                ← Complete guide (start here)
    ├── 📄 README.md               ← Installation & usage
    ├── 📄 COMMANDS.md             ← CLI reference
    ├── 📄 FIXES.md                ← Error solutions
    ├── 📄 QUICK_REFERENCE.md      ← OPA patterns
    ├── 📄 WORKFLOW.md             ← Visual diagrams
    └── 📄 EXPECTED_OUTPUT.md      ← Troubleshooting
```

## 📚 Documentation

| Document | Purpose |
|----------|---------|
| [docs/INDEX.md](docs/INDEX.md) | **START HERE** - Complete overview |
| [docs/README.md](docs/README.md) | Installation & setup guide |
| [docs/FIXES.md](docs/FIXES.md) | Before/after error fixes |
| [docs/QUICK_REFERENCE.md](docs/QUICK_REFERENCE.md) | OPA pattern cheat sheet |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Visual workflow diagrams |
| [docs/COMMANDS.md](docs/COMMANDS.md) | CLI command reference |
| [docs/EXPECTED_OUTPUT.md](docs/EXPECTED_OUTPUT.md) | Troubleshooting guide |

## 🎯 What's Included

### Policy Files

**Basic Policies** (`policy/terraform.rego`):
- ❌ S3 buckets must have Name tag
- 🚨 Security groups cannot allow all traffic
- 🏷️ All resources need Environment tag
- 📝 S3 bucket naming conventions
- 💰 Cost-efficient instance type warnings

**Advanced Policies** (`policy/advanced_terraform.rego`):
- 🔒 S3 encryption enforcement
- 🚨 SSH/RDP not open to internet
- 🔐 IMDSv2 requirements
- 📊 Monitoring requirements
- 💾 Backup retention policies
- 👤 Owner tag recommendations
- 🌐 Public accessibility warnings

### Sample Files

**main.tf** - Terraform configuration with intentional violations:
- S3 bucket without Name tag
- EC2 instance without Environment tag
- Security group allowing all traffic from internet

## 🔧 Usage Examples

### Test Terraform Files
```bash
# Test single file
conftest test main.tf --parser=hcl2

# Test all .tf files
conftest test *.tf --parser=hcl2

# Test with specific policy
conftest test main.tf --policy ./policy --parser=hcl2
```

### Test with Terraform Plan
```bash
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json
```

### Verify Policies
```bash
# Check if policies compile
conftest verify

# Debug mode
conftest test main.tf --parser=hcl2 --trace
```

## 🐛 Troubleshooting

### "All tests pass" but you expect failures?

**Solution 1**: Test HCL directly
```bash
conftest test main.tf --parser=hcl2
```

**Solution 2**: Check policy location
```bash
ls -la policy/
# Should show: terraform.rego and advanced_terraform.rego
```

**Solution 3**: Verify policies compile
```bash
conftest verify
```

See [docs/EXPECTED_OUTPUT.md](docs/EXPECTED_OUTPUT.md) for detailed troubleshooting.

## 🎓 Key Features

### ✅ Fixed Unsafe Variable Errors

**Before (Error):**
```rego
deny contains msg if {
    resource := input.resource.aws_s3_bucket[_]  # ERROR!
}
```

**After (Fixed):**
```rego
deny contains msg if {
    some bucket_name, bucket in input.resource.aws_s3_bucket
    msg := sprintf("Bucket '%s' has issues", [bucket_name])
}
```

### ✅ Self-Explanatory Messages

Every violation includes:
- 🎨 **Icon**: Visual severity indicator
- 📋 **Category**: Clear issue type (SECURITY RISK, MISSING TAG)
- 📖 **Context**: Why it matters
- 📊 **Details**: Current problematic value
- ✏️ **Action**: How to fix it

## 📦 Download & Use

### Download This Project

You can download all files from the outputs directory.

### Copy to Your Project

```bash
# Copy policy files to your Terraform project
cp -r policy/ /path/to/your/terraform/project/

# Test your Terraform files
cd /path/to/your/terraform/project/
conftest test main.tf --parser=hcl2
```

### Customize Policies

Edit `policy/terraform.rego` or `policy/advanced_terraform.rego` to match your requirements.

## 🔗 CI/CD Integration

### GitHub Actions

```yaml
- name: Run Conftest
  run: |
    terraform init
    terraform plan -out=tfplan.binary
    terraform show -json tfplan.binary > tfplan.json
    conftest test tfplan.json --fail-on-warn
```

### GitLab CI

```yaml
conftest:
  stage: test
  script:
    - terraform init
    - terraform plan -out=tfplan.binary
    - terraform show -json tfplan.binary > tfplan.json
    - conftest test tfplan.json
```

## 📖 Learning Path

1. **Start Here**: Read [docs/INDEX.md](docs/INDEX.md)
2. **Setup**: Follow [docs/README.md](docs/README.md)
3. **Run Demo**: Execute `./test-simple.sh`
4. **Understand**: Review [docs/WORKFLOW.md](docs/WORKFLOW.md)
5. **Write Policies**: Use [docs/QUICK_REFERENCE.md](docs/QUICK_REFERENCE.md)
6. **Troubleshoot**: Check [docs/FIXES.md](docs/FIXES.md)

## 🌟 Highlights

- ✅ No unsafe variable errors - all code follows Rego v1 best practices
- ✅ Clear error messages - know exactly what's wrong and how to fix it
- ✅ Production-ready - based on real-world security requirements
- ✅ Well-documented - multiple guides for different needs
- ✅ Complete example - everything you need to get started

## 📞 Common Commands

```bash
# Quick test
conftest test main.tf --parser=hcl2

# Full test with plan
terraform init && terraform plan -out=tfplan.binary && \
  terraform show -json tfplan.binary | conftest test -

# Verify policies
conftest verify

# Debug mode
conftest test main.tf --parser=hcl2 --trace

# Test with output format
conftest test main.tf --parser=hcl2 --output json
```

## 🆘 Getting Help

- See [docs/EXPECTED_OUTPUT.md](docs/EXPECTED_OUTPUT.md) for troubleshooting
- Check [docs/FIXES.md](docs/FIXES.md) for common errors
- Review [docs/COMMANDS.md](docs/COMMANDS.md) for CLI reference

## 📚 Additional Resources

- [OPA Documentation](https://www.openpolicyagent.org/docs/latest/)
- [Conftest Documentation](https://www.conftest.dev/)
- [Rego Playground](https://play.openpolicyagent.org/)
- [Terraform JSON Format](https://www.terraform.io/internals/json-format)

---

**Ready to start?** Run `./test-simple.sh` or read [docs/INDEX.md](docs/INDEX.md)! 🚀
