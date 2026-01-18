#!/usr/bin/env bash
set -e

for file in default/*.json; do
  echo "🔍 Validating $file"
  jq . "$file" > /dev/null
  ajv validate -s schemas/api-schema.json -d "$file"
done

echo "✅ All JSON files are valid"
