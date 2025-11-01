# 🚀 START HERE

## Welcome to Terraform Conftest OPA Policy Example!

This is a **complete, working example** of using Conftest with OPA to validate Terraform configurations.

---

## ⚡ Quick Start (60 seconds)

### Step 1: Check Prerequisites
```bash
# Do you have Conftest installed?
conftest --version

# No? Install it:
# macOS: brew install conftest
# Linux: See README.md for download link
```

### Step 2: Run the Test
```bash
# Make script executable
chmod +x test-simple.sh

# Run it!
./test-simple.sh
```

### Step 3: See the Results
You should see violations like:
```
❌ MISSING NAME TAG: S3 bucket 'public_bucket' must have a 'Name' tag
🚨 SECURITY RISK: Security group 'allow_all' allows ALL inbound traffic
🏷️  MISSING ENVIRONMENT TAG: aws_instance 'web' must have 'Environment' tag
```

**🎉 Congratulations!** You just validated Terraform with OPA policies!

---

## 📁 What's in This Project?

```
terraform-conftest-example/
│
├── README.md              ← Main documentation (read this next)
├── START_HERE.md          ← This file
│
├── main.tf                ← Sample Terraform (with violations)
├── test-simple.sh         ← Quick test ⭐ Recommended
│
├── policy/                ← Your OPA policies live here
│   ├── terraform.rego     ← Basic policies
│   └── advanced_terraform.rego ← Advanced policies
│
└── docs/                  ← Complete documentation
    └── INDEX.md           ← Master guide
```

---

## 🎯 Where Rego Files Should Be

### ✅ Correct Location (Current Setup)
```
project-root/
└── policy/               ← Conftest looks here by default
    ├── terraform.rego
    └── advanced_terraform.rego
```

**Why?**
- `policy/` is Conftest's **default directory**
- No need to specify `--policy` flag
- Industry standard convention

**Run from project root:**
```bash
conftest test main.tf --parser=hcl2
```

Conftest automatically finds all `.rego` files in `policy/`

---

## 📚 Next Steps

### For Learning
1. ✅ You're here (START_HERE.md)
2. 📖 Read [README.md](README.md) for full overview
3. 🎓 Study [docs/INDEX.md](docs/INDEX.md) for deep dive
4. 🐛 Check [docs/FIXES.md](docs/FIXES.md) for common errors

### For Using This
1. 📋 Copy `policy/` directory to your project
2. ✏️ Customize the `.rego` files
3. 🧪 Test: `conftest test your-file.tf --parser=hcl2`
4. 🚀 Integrate into CI/CD (see [docs/COMMANDS.md](docs/COMMANDS.md))

---

## 🔥 Most Important Files

| File | Why Read It |
|------|-------------|
| [README.md](README.md) | Overview & quick start |
| [docs/INDEX.md](docs/INDEX.md) | Complete guide |
| [docs/FIXES.md](docs/FIXES.md) | Solve common errors |
| [DIRECTORY_TREE.md](DIRECTORY_TREE.md) | Understand structure |

---

## 💡 Key Features

✅ **Fixed Errors** - All unsafe variable errors fixed  
✅ **Clear Messages** - Self-explanatory error messages with emojis  
✅ **Complete Docs** - 8 documentation files covering everything  
✅ **Production Ready** - Based on real-world requirements  

---

## 🆘 Having Issues?

### "All tests pass" but you expect failures?
Run: `conftest test main.tf --parser=hcl2`

See: [docs/EXPECTED_OUTPUT.md](docs/EXPECTED_OUTPUT.md)

### "Policy not found" error?
Check: `ls policy/` (should show .rego files)

### Unsafe variable errors?
See: [docs/FIXES.md](docs/FIXES.md)

---

## 📞 Quick Commands

```bash
# Test Terraform files
conftest test main.tf --parser=hcl2

# Verify policies compile
conftest verify

# Debug mode
conftest test main.tf --parser=hcl2 --trace

# Test with plan
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test tfplan.json
```

---

## 🎓 Learning Path

```
┌─────────────────┐
│  START_HERE.md  │ ← You are here
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   README.md     │ ← Read this next
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Run test-simple │ ← See it work
│      .sh        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ docs/INDEX.md   │ ← Deep dive
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Customize &     │ ← Use in your
│  Deploy         │   project
└─────────────────┘
```

---

## ✨ You're All Set!

**Next:** Read [README.md](README.md) or run `./test-simple.sh`

Questions? Check the `docs/` folder - we've got you covered! 🎉
