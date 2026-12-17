#!/bin/bash
# Run with: ./merge-prs.sh
# Preview without merging: DRY_RUN=true ./merge-prs.sh

# =========================================================
# 📦 CONFIG
# =========================================================

branches=(
  "amr"
  "dim"
  "pmr"
  "mra"
  "dir"
  "miq"
  "sdi"
  "mpu"
  "idi"
  "rih"
  # "imd"
  # "ira"
)

MERGE_DELAY_SECONDS=${MERGE_DELAY_SECONDS:-360} # 2 minutes between each merged PR
MERGE_METHOD=${MERGE_METHOD:-"--merge"}       # Options: --merge | --squash | --rebase
DRY_RUN=${DRY_RUN:-false}                     # Set true to preview without merging

# =========================================================
# 🧠 FUNCTIONS
# =========================================================

merge_pull_requests() {
  if ! command -v gh &>/dev/null; then
    echo "❌ GitHub CLI (gh) not installed."
    echo "👉 Install it from: https://cli.github.com/"
    exit 1
  fi

  local merged_count=0

  for branch in "${branches[@]}"; do
    local BASE_BRANCH="$branch"
    local DEV_BRANCH="${branch}-dev"

    echo "🔍 Checking open PR: $DEV_BRANCH → $BASE_BRANCH"

    local pr_number
    pr_number=$(gh pr list \
      --head "$DEV_BRANCH" \
      --base "$BASE_BRANCH" \
      --state open \
      --json number \
      --jq '.[0].number // empty')

    if [ -z "$pr_number" ]; then
      echo "⚠️ No open PR found for $DEV_BRANCH → $BASE_BRANCH. Skipping."
      continue
    fi

    # Wait before merging the next PR so we never sleep unnecessarily at the end
    if (( merged_count > 0 )); then
      if [ "$DRY_RUN" = true ]; then
        echo "🧪 [DRY RUN] Would wait ${MERGE_DELAY_SECONDS}s before merging PR #$pr_number"
      else
        echo "⏳ Waiting ${MERGE_DELAY_SECONDS}s (6 min) before merging next PR..."
        sleep "$MERGE_DELAY_SECONDS"
      fi
    fi

    if [ "$DRY_RUN" = true ]; then
      echo "🧪 [DRY RUN] Would merge PR #$pr_number ($DEV_BRANCH → $BASE_BRANCH) with $MERGE_METHOD (keeping $DEV_BRANCH)"
      ((merged_count++))
      continue
    fi

    echo "🔀 Merging PR #$pr_number ($DEV_BRANCH → $BASE_BRANCH)..."
    if gh pr merge "$pr_number" "$MERGE_METHOD"; then
      echo "✅ Merged PR #$pr_number ($DEV_BRANCH → $BASE_BRANCH)"
      ((merged_count++))
    else
      echo "❌ Failed to merge PR #$pr_number ($DEV_BRANCH → $BASE_BRANCH). Continuing."
    fi
  done

  echo "📊 Total PRs processed/merged: $merged_count"
}

# =========================================================
# 🚦 EXECUTION
# =========================================================

merge_pull_requests
echo "🎉 Operation completed!"
