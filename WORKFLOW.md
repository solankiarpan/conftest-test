# Terraform Conftest Workflow

```
┌─────────────────────────────────────────────────────────────────────┐
│                     CONFTEST WORKFLOW                                │
└─────────────────────────────────────────────────────────────────────┘

Step 1: Write Terraform Code
┌──────────────────┐
│   main.tf        │
│  ┌────────────┐  │
│  │ resource   │  │
│  │ "aws_s3    │  │
│  │  _bucket"  │  │
│  └────────────┘  │
└──────────────────┘
         │
         ▼
Step 2: Initialize & Plan
┌──────────────────┐
│ terraform init   │
│ terraform plan   │
│  -out=tfplan     │
└──────────────────┘
         │
         ▼
Step 3: Convert to JSON
┌──────────────────┐
│ terraform show   │
│  -json tfplan    │
│  > tfplan.json   │
└──────────────────┘
         │
         ▼
Step 4: Write Policies
┌──────────────────────────┐
│  policy/terraform.rego   │
│  ┌────────────────────┐  │
│  │ package main       │  │
│  │                    │  │
│  │ deny contains msg  │  │
│  │   if { ... }       │  │
│  └────────────────────┘  │
└──────────────────────────┘
         │
         ▼
Step 5: Test with Conftest
┌──────────────────────────┐
│ conftest test            │
│   tfplan.json            │
└──────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│           RESULTS                        │
├─────────────────────────────────────────┤
│ ✓ PASS: Compliant resources             │
│ ✗ FAIL: Policy violations (deny)        │
│ ⚠ WARN: Best practice warnings (warn)   │
└─────────────────────────────────────────┘
         │
         ├─── PASS ────► Deploy ✓
         │
         └─── FAIL ────► Fix Issues ✗
                              │
                              ▼
                        Update main.tf
                              │
                              └────┐
                                   │
                           (repeat from Step 2)


┌─────────────────────────────────────────────────────────────────────┐
│                    POLICY STRUCTURE                                  │
└─────────────────────────────────────────────────────────────────────┘

policy/terraform.rego
├── package main              # Package declaration
├── import rego.v1           # Import Rego v1 syntax
│
├── deny { }                 # Critical violations (fail build)
│   ├── Security issues      # 🚨 Block deployment
│   ├── Compliance issues    # 🔒 Regulatory requirements
│   └── Required standards   # 🏷️  Must-have configurations
│
└── warn { }                 # Best practices (don't fail)
    ├── Recommendations      # 💡 Suggestions
    ├── Cost optimization    # 💰 Cost warnings
    └── Documentation        # 📝 Nice-to-haves


┌─────────────────────────────────────────────────────────────────────┐
│                    ERROR MESSAGE ANATOMY                             │
└─────────────────────────────────────────────────────────────────────┘

FAIL - tfplan.json - main - 🚨 SECURITY RISK: Security group 'allow_all' 
allows ALL inbound traffic from the internet (0.0.0.0/0). Restrict access 
to specific ports and IPs.

│      │             │      │                    │
│      │             │      │                    └─► Action: What to do
│      │             │      └──────────────────────► Details: What's wrong
│      │             └─────────────────────────────► Package: Policy package
│      └───────────────────────────────────────────► File: Terraform plan
└──────────────────────────────────────────────────► Status: FAIL/WARN


┌─────────────────────────────────────────────────────────────────────┐
│                    CI/CD INTEGRATION                                 │
└─────────────────────────────────────────────────────────────────────┘

GitHub Actions / GitLab CI / Jenkins
┌────────────────────────────────────┐
│  1. git push                       │
│          ▼                         │
│  2. terraform plan                 │
│          ▼                         │
│  3. conftest test                  │
│          ▼                         │
│     ┌─────────┐                    │
│     │ PASS?   │                    │
│     └─────────┘                    │
│        │    │                      │
│     Yes│    │No                    │
│        │    │                      │
│        ▼    ▼                      │
│    Deploy  Reject PR               │
│              └─► Comment violations│
└────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────────┐
│                    POLICY SEVERITY LEVELS                            │
└─────────────────────────────────────────────────────────────────────┘

┌──────────┬───────────┬─────────────────────────────────────┐
│ Severity │ Rule Type │ Action                              │
├──────────┼───────────┼─────────────────────────────────────┤
│ CRITICAL │ deny { }  │ ⛔ Block deployment                 │
│          │           │ 🚨 Security vulnerabilities         │
│          │           │ 🔒 Missing encryption               │
├──────────┼───────────┼─────────────────────────────────────┤
│ HIGH     │ deny { }  │ ⛔ Block deployment                 │
│          │           │ 🏷️  Missing required tags           │
│          │           │ ⚙️  Compliance violations           │
├──────────┼───────────┼─────────────────────────────────────┤
│ MEDIUM   │ warn { }  │ ⚠️  Allow but notify                │
│          │           │ 💰 Cost concerns                    │
│          │           │ 📝 Naming issues                    │
├──────────┼───────────┼─────────────────────────────────────┤
│ LOW      │ warn { }  │ ℹ️  Informational                   │
│          │           │ 👤 Best practices                   │
│          │           │ 💡 Recommendations                  │
└──────────┴───────────┴─────────────────────────────────────┘
```
