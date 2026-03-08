#!/bin/bash
# Template Validation Script
# Validates all GitLab CI templates for syntax errors

set -e

echo "🔍 Validating GitLab CI templates..."

TEMPLATES_DIR="templates"
ERRORS=0

# Check if yamllint is available
if ! command -v yamllint &> /dev/null; then
    echo "Installing yamllint..."
    pip install yamllint
fi

# Validate each YAML file
for file in $(find "${TEMPLATES_DIR}" -name "*.yml" -type f); do
    echo "Validating: ${file}"
    
    if yamllint -d relaxed "${file}" > /dev/null 2>&1; then
        echo "  ✅ Valid"
    else
        echo "  ❌ Invalid"
        yamllint -d relaxed "${file}"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check for required fields in templates
echo ""
echo "🔍 Checking for required GitLab CI fields..."

for file in $(find "${TEMPLATES_DIR}" -name "*.yml" -type f); do
    echo "Checking: ${file}"
    
    # Check for at least one job definition (not starting with .)
    if grep -qE "^[a-zA-Z]" "${file}"; then
        echo "  ✅ Has job definitions"
    else
        echo "  ⚠️  No job definitions found (might be all hidden jobs)"
    fi
done

echo ""
if [ ${ERRORS} -eq 0 ]; then
    echo "✅ All templates validated successfully!"
    exit 0
else
    echo "❌ ${ERRORS} template(s) have validation errors"
    exit 1
fi
