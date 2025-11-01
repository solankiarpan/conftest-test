#!/bin/bash

set -e

echo "==================================="
echo "Terraform Conftest OPA Policy Demo"
echo "==================================="
echo ""

# Check if conftest is installed
if ! command -v conftest &> /dev/null; then
    echo "❌ Conftest is not installed!"
    echo "Install it with: brew install conftest (macOS) or see README.md for other platforms"
    exit 1
fi

echo "✓ Prerequisites check passed"
echo ""

echo "🔍 Testing Terraform files directly with Conftest..."
echo ""
echo "===== CONFTEST RESULTS ====="
conftest test main.tf --parser=hcl2 || true
echo "============================="
echo ""

echo "📝 Policy files used:"
echo "  - policy/terraform.rego (basic policies)"
echo "  - policy/advanced_terraform.rego (advanced policies)"
echo ""
echo "📝 Terraform file tested: main.tf"
echo ""

echo "ℹ️  Note: Testing HCL directly is simpler but less comprehensive"
echo "ℹ️  For full testing, use: terraform plan + conftest test tfplan.json"
echo ""
echo "Demo complete! Check the output above for policy violations."
