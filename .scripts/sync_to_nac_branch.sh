#!/bin/bash
set -e

# === Configuration ===
PRIVATE_REPO_PATH="$(pwd)"
PUBLIC_REPO_PATH="git@github.com:netascode/nac-branch.git"
TARGET_BRANCH="public-sync"   # branch in public repo

# === Temporary staging ===
TEMP_DIR=$(mktemp -d)
echo "Using temp directory: $TEMP_DIR"

# --- Copy selected files ---
mkdir -p "$TEMP_DIR/rules"
cp "$PRIVATE_REPO_PATH/.rules/101_unique_keys.py" "$TEMP_DIR/rules/"

cp -r "$PRIVATE_REPO_PATH/data" "$TEMP_DIR/"
cp -r "$PRIVATE_REPO_PATH/docs" "$TEMP_DIR/"

mkdir -p "$TEMP_DIR/tests/templates"
cp "$PRIVATE_REPO_PATH/tests/templates/meraki_request.py" "$TEMP_DIR/tests/templates/"
cp "$PRIVATE_REPO_PATH/tests/templates/myutils.py" "$TEMP_DIR/tests/templates/"

mkdir -p "$TEMP_DIR/tests/templates/config"
cp "$PRIVATE_REPO_PATH/tests/templates/config/__init__.robot" "$TEMP_DIR/tests/templates/config/"
cp "$PRIVATE_REPO_PATH/tests/templates/config/networks_list.robot" "$TEMP_DIR/tests/templates/config/"
cp "$PRIVATE_REPO_PATH/tests/templates/config/networks_appliance_traffic_shaping_rules.robot" "$TEMP_DIR/tests/templates/config/"

mkdir -p "$TEMP_DIR/workspaces"
cp -r "$PRIVATE_REPO_PATH/workspaces/main.tf" "$TEMP_DIR/workspaces/"

awk '
  BEGIN { skip=0; brace_count=0 }

  # Detect start of terraform block
  /terraform[[:space:]]*\{/ { 
    skip=1; brace_count=1; next 
  }

  # If we are skipping, count braces
  skip {
    brace_count += gsub(/\{/, "{")
    brace_count -= gsub(/\}/, "}")
    if (brace_count == 0) {
      skip=0
    }
    next
  }

  # Print lines not in skipped block
  { print }
' "$PRIVATE_REPO_PATH/main.tf" > "$TEMP_DIR/main.tf"

cp "$PRIVATE_REPO_PATH/Changelog.md" "$TEMP_DIR/" || true
cp "$PRIVATE_REPO_PATH/LICENSE" "$TEMP_DIR/" || true
cp "$PRIVATE_REPO_PATH/Readme.md" "$TEMP_DIR/" || cp "$PRIVATE_REPO_PATH/README.md" "$TEMP_DIR/" || true

# # === Copy into public repo ===
# cd "$PUBLIC_REPO_PATH"

# # Checkout or create branch
# if git show-ref --verify --quiet refs/heads/$TARGET_BRANCH; then
#     git checkout $TARGET_BRANCH
# else
#     git checkout -b $TARGET_BRANCH
# fi

# # Copy staged files
# cp -r "$TEMP_DIR/"* "$PUBLIC_REPO_PATH/"

# # Commit and push
# git add .
# git commit -m "Sync selected files from private repo"
# git push -u origin $TARGET_BRANCH

# # Cleanup
# rm -rf "$TEMP_DIR"
# echo "Done! Files synced to branch '$TARGET_BRANCH'."
