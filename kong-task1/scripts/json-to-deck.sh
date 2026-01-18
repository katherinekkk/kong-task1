#!/usr/bin/env bash
set -e

INPUT_DIR="$1"
OUTPUT="$2"

echo "_format_version: \"3.0\"" > "$OUTPUT"
echo "services:" >> "$OUTPUT"

for f in "$INPUT_DIR"/*.json; do
  echo "Processing $f"

  jq -r '
    "- name: \(.service.name)\n" +
    "  protocol: \(.service.protocol)\n" +
    "  host: \(.service.host)\n" +
    "  port: \(.service.port)\n" +
    "  path: \(.service.path)\n" +
    "  routes:\n" +
    "  - name: \(.route.name)\n" +
    "    paths:\n" +
    (.route.paths | map("    - " + .) | join("\n")) + "\n" +
    "    methods:\n" +
    (.route.methods | map("    - " + .) | join("\n")) + "\n" +

    # attach plugins to route or service safely
    "    plugins:\n" +
    (
      .plugins // [] |
      map(
        "    - name: \(.name)\n" +
        (if .config then
          "      config:\n" +
          (.config | to_entries[] | "        \(.key): \(.value)\n")
        else "" end)
      ) | join("")
    )
  ' "$f" >> "$OUTPUT"

done

echo "✅ workspace.yaml is generated"
