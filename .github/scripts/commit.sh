#!/usr/bin/env bash
# Commits the working tree changes to the current branch through the GitHub API, so that GitHub signs the commit.
# Usage: commit.sh <message>
set -euo pipefail

message="$1"
repo="${GITHUB_REPOSITORY:?}"
branch="${GITHUB_REF_NAME:?}"

git add -A
if git diff --cached --quiet; then
  echo "No changes."
  exit 0
fi

additions='[]'
deletions='[]'
while IFS=$'\t' read -r status path; do
  if [ "$status" = "D" ]; then
    deletions="$(jq --arg p "$path" '. + [{path: $p}]' <<<"$deletions")"
  else
    additions="$(jq --arg p "$path" --arg c "$(base64 < "$path" | tr -d '\n')" '. + [{path: $p, contents: $c}]' <<<"$additions")"
  fi
done < <(git diff --cached --name-status --no-renames)

jq -n \
  --arg repo "$repo" --arg branch "$branch" --arg head "$(git rev-parse HEAD)" --arg message "$message" \
  --argjson additions "$additions" --argjson deletions "$deletions" \
  '{
    query: "mutation($input: CreateCommitOnBranchInput!) { createCommitOnBranch(input: $input) { commit { url } } }",
    variables: {input: {
      branch: {repositoryNameWithOwner: $repo, branchName: $branch},
      expectedHeadOid: $head,
      message: {headline: $message},
      fileChanges: {additions: $additions, deletions: $deletions}
    }}
  }' > "$RUNNER_TEMP/commit.json"

gh api graphql --input "$RUNNER_TEMP/commit.json" --jq '.data.createCommitOnBranch.commit.url'
