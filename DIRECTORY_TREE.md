# Complete Directory Structure

## Visual Tree

```
terraform-conftest-example/
│
├── README.md                      ← 🎯 START HERE - Main project documentation
├── .gitignore                     ← Git ignore patterns
├── PROJECT_STRUCTURE.md           ← Directory layout explanation
├── DIRECTORY_TREE.md              ← This file
│
├── main.tf                        ← Sample Terraform configuration
├── test-simple.sh                 ← Quick test (HCL parser) ⭐ Recommended
├── test.sh                        ← Full test (Terraform plan)
│
├── policy/                        ← ⚙️ OPA Policy Files (Conftest looks here)
│   ├── terraform.rego             ← Basic policies (5 rules)
│   └── advanced_terraform.rego    ← Advanced policies (15+ rules)
│
└── docs/                          ← 📚 Complete Documentation
    ├── INDEX.md                   ← Master guide & navigation
    ├── README.md                  ← Installation & basic usage
    ├── COMMANDS.md                ← CLI command reference
    ├── FIXES.md                   ← Before/after error fixes
    ├── QUICK_REFERENCE.md         ← OPA/Rego pattern cheat sheet
    ├── WORKFLOW.md                ← Visual workflow diagrams
    ├── STRUCTURE.md               ← Detailed structure info
    └── EXPECTED_OUTPUT.md         ← Troubleshooting guide
```

## File Count

```
Total: 17 files in 3 directories

Root Level:          5 files
├── README.md
├── .gitignore
├── PROJECT_STRUCTURE.md
├── DIRECTORY_TREE.md
├── main.tf
├── test-simple.sh
└── test.sh

policy/:             2 files
├── terraform.rego
└── advanced_terraform.rego

docs/:               8 files
├── INDEX.md
├── README.md
├── COMMANDS.md
├── FIXES.md
├── QUICK_REFERENCE.md
├── WORKFLOW.md
├── STRUCTURE.md
└── EXPECTED_OUTPUT.md
```

## Directory Purposes

### Root Directory (`/`)
**Purpose**: Main project files and entry points

**Contains**:
- `README.md` - Main project documentation
- `main.tf` - Example Terraform configuration
- `test-simple.sh` - Quick test script (recommended)
- `test.sh` - Full Terraform plan test script

**Use**: This is where you run Conftest commands from

---

### Policy Directory (`policy/`)
**Purpose**: OPA/Rego policy files

**Contains**:
- `terraform.rego` - Basic validation policies
- `advanced_terraform.rego` - Advanced security & compliance policies

**Why this location?**
- Conftest default directory
- Automatically scanned for `.rego` files
- No need to specify `--policy` flag

**Add more policies**: Just drop `.rego` files here!

---

### Documentation Directory (`docs/`)
**Purpose**: Comprehensive guides and references

**Contains**:
- Installation guides
- Usage examples
- Troubleshooting help
- Pattern references
- Workflow diagrams

**Navigate from**: `docs/INDEX.md` (master guide)

---

## File Sizes

```
Root Files:           ~15 KB
├── README.md                    7.5 KB  (main guide)
├── main.tf                      1.5 KB  (sample config)
├── test-simple.sh              ~1.0 KB  (test script)
├── test.sh                     ~1.5 KB  (test script)
├── PROJECT_STRUCTURE.md        ~2.0 KB
├── DIRECTORY_TREE.md           ~2.0 KB
└── .gitignore                  ~0.5 KB

Policy Files:         ~10 KB
├── terraform.rego               2.3 KB  (basic)
└── advanced_terraform.rego      8.0 KB  (advanced)

Documentation:        ~53 KB
├── INDEX.md                     7.4 KB
├── README.md                    5.3 KB
├── COMMANDS.md                  6.6 KB
├── FIXES.md                     6.6 KB
├── QUICK_REFERENCE.md           6.8 KB
├── WORKFLOW.md                  9.8 KB
├── STRUCTURE.md                 8.3 KB
└── EXPECTED_OUTPUT.md           7.0 KB

Total Project Size:   ~78 KB
```

## Key File Locations

### Where Conftest Looks for Policies

By default, Conftest searches in:
```
./policy/              ← Current directory's policy folder
```

When you run:
```bash
conftest test main.tf --parser=hcl2
```

Conftest automatically loads:
```
./policy/terraform.rego
./policy/advanced_terraform.rego
./policy/*.rego        (any other .rego files)
```

### Where to Put Your Terraform Files

Terraform files should be in the **project root** or subdirectories:
```
terraform-conftest-example/
├── main.tf            ← Root level (typical)
├── variables.tf
├── outputs.tf
│
└── modules/           ← Or organized in modules
    ├── vpc/
    │   └── main.tf
    └── ec2/
        └── main.tf
```

Test them with:
```bash
# Root level files
conftest test main.tf --parser=hcl2

# All .tf files
conftest test *.tf --parser=hcl2

# Module files
conftest test modules/**/*.tf --parser=hcl2
```

## Generated Files (Not in Repository)

When you run Terraform and Conftest, these files are created:

```
terraform-conftest-example/
├── .terraform/             ← Terraform plugins (auto-created)
├── .terraform.lock.hcl     ← Provider lock file
├── tfplan.binary           ← Binary plan file
├── tfplan.json             ← JSON plan for Conftest
└── results.json            ← Conftest output (optional)
```

These are excluded in `.gitignore` and should NOT be committed.

## Quick Navigation

| I want to... | Go to... |
|--------------|----------|
| Get started | `README.md` (root) |
| Understand structure | `PROJECT_STRUCTURE.md` or this file |
| Learn policies | `docs/INDEX.md` |
| Fix errors | `docs/FIXES.md` |
| Write policies | `docs/QUICK_REFERENCE.md` |
| Run tests | `./test-simple.sh` |
| See commands | `docs/COMMANDS.md` |
| Troubleshoot | `docs/EXPECTED_OUTPUT.md` |

## How to Use This Project

### For Learning
```
1. Read README.md (root)
2. Run ./test-simple.sh
3. Read docs/INDEX.md
4. Explore docs/FIXES.md
5. Study docs/QUICK_REFERENCE.md
```

### For Your Project
```
1. Copy policy/ directory to your project
2. Copy .gitignore
3. Customize policy/*.rego files
4. Run: conftest test your-file.tf --parser=hcl2
```

### For CI/CD
```
1. Copy policy/ to your repo
2. Add Conftest to your pipeline
3. Use: conftest test tfplan.json
4. See docs/COMMANDS.md for examples
```

## Directory Standards

This project follows:
- ✅ Conftest default directory convention (`policy/`)
- ✅ Clear separation of concerns (code, policies, docs)
- ✅ Industry best practices
- ✅ Git-friendly structure (.gitignore included)
- ✅ CI/CD ready layout

## Portable Structure

You can copy this structure to any project:

```bash
# Copy just the policy files
cp -r policy/ /your-project/

# Copy with documentation
cp -r policy/ docs/ .gitignore /your-project/

# Copy everything
cp -r * /your-project/
```

