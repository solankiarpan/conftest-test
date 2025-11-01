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

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed!"
    echo "Install it with: brew install terraform (macOS)"
    exit 1
fi

echo "✓ Prerequisites check passed"
echo ""

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init -upgrade > /dev/null 2>&1
echo "✓ Terraform initialized"
echo ""

# Create Terraform plan
echo "📋 Creating Terraform plan..."
terraform plan -out=tfplan.binary > /dev/null 2>&1
echo "✓ Plan created"
echo ""

# Convert plan to JSON
echo "🔄 Converting plan to JSON..."
terraform show -json tfplan.binary > tfplan.json
echo "✓ JSON generated"
echo ""

# Run Conftest
echo "🔍 Running Conftest policy validation..."
echo ""
echo "===== CONFTEST RESULTS ====="
conftest test tfplan.json || true
echo "============================="
echo ""

# Verify policy file
echo "📝 Policy file location: policy/terraform.rego"
echo "📝 Terraform file: main.tf"
echo ""

echo "Demo complete! Check the output above for policy violations."
