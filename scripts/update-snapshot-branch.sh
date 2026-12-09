#!/usr/bin/env bash
# Updates the snapshot branch, that follows main, but has the Dockerfile based on the latest
# almondsh/almond-snapshot image (built from the main branch of almond after each push to it), so
# that the examples can be run on Binder with the latest almond, at
# https://mybinder.org/v2/gh/almond-sh/examples/snapshot?urlpath=lab%2Ftree%2Findex.ipynb
#
# The image is pinned by digest, so that the branch gets a new commit whenever the image changes:
# Binder builds images per commit, and wouldn't pick a newer almondsh/almond-snapshot otherwise.
# The snapshot branch is main plus a single commit changing the Dockerfile, and is force-pushed
# when main or the image change.
#
# Usage: scripts/update-snapshot-branch.sh [--push]
# Without --push, only prints what would be pushed. Requires curl, jq and git, and is run from
# a checkout of the repository with main checked out. On GitHub Actions, the commit it pushes, if any,
# is the 'pushed' output of its step.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

IMAGE="${IMAGE:-almondsh/almond-snapshot}"
TAG="${TAG:-latest}"
BRANCH=snapshot
PUSH=false
if [[ ${1:-} == --push ]]; then
  PUSH=true
fi

# digest of the multi-platform image (its index), from the Docker Hub registry
TOKEN="$(curl -fsSL "https://auth.docker.io/token?service=registry.docker.io&scope=repository:$IMAGE:pull" | jq -r .token)"
DIGEST="$(
  curl -fsSI \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.oci.image.index.v1+json" \
    -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
    -H "Accept: application/vnd.oci.image.manifest.v1+json" \
    -H "Accept: application/vnd.docker.distribution.manifest.v2+json" \
    "https://registry-1.docker.io/v2/$IMAGE/manifests/$TAG" |
    tr -d '\r' |
    awk 'tolower($1) == "docker-content-digest:" { print $2 }'
)" || true
[[ $DIGEST == sha256:* ]] || { echo "Could not get the digest of $IMAGE:$TAG (does it exist?)" >&2; exit 1; }
echo "$IMAGE:$TAG is $DIGEST"

MAIN="$(git rev-parse HEAD)"
FROM_LINE="FROM $IMAGE:$TAG@$DIGEST"
[[ $(grep -c "^FROM almondsh/almond[-a-z]*:" Dockerfile) == 1 ]] || { echo "Expected a single 'FROM almondsh/almond…' line in Dockerfile" >&2; exit 1; }

# The commit is created with a temporary index, so that the working tree and the index are left as is
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
sed "s|^FROM almondsh/almond[-a-z]*:.*|$FROM_LINE|" Dockerfile > "$WORK/Dockerfile"
export GIT_INDEX_FILE="$WORK/index"
git read-tree "$MAIN"
BLOB="$(git hash-object -w "$WORK/Dockerfile")"
git update-index --cacheinfo "100644,$BLOB,Dockerfile"
TREE="$(git write-tree)"
unset GIT_INDEX_FILE

# Nothing to do if the snapshot branch already is main plus the same change
if git fetch -q origin "refs/heads/$BRANCH" 2>/dev/null; then
  CURRENT="$(git rev-parse FETCH_HEAD)"
  if [[ $(git rev-parse "$CURRENT^{tree}") == "$TREE" && $(git rev-parse "$CURRENT^") == "$MAIN" ]]; then
    echo "$BRANCH is up-to-date ($CURRENT)"
    exit 0
  fi
fi

COMMIT="$(
  GIT_AUTHOR_NAME="github-actions[bot]" GIT_AUTHOR_EMAIL="41898282+github-actions[bot]@users.noreply.github.com" \
  GIT_COMMITTER_NAME="github-actions[bot]" GIT_COMMITTER_EMAIL="41898282+github-actions[bot]@users.noreply.github.com" \
    git commit-tree "$TREE" -p "$MAIN" -m "Use $IMAGE:$TAG" -m "$FROM_LINE"
)"
git --no-pager show --stat "$COMMIT"
git --no-pager diff "$MAIN" "$COMMIT"

if [[ $PUSH == true ]]; then
  git push --force origin "$COMMIT:refs/heads/$BRANCH"
  if [[ -n ${GITHUB_OUTPUT:-} ]]; then
    echo "pushed=$COMMIT" >> "$GITHUB_OUTPUT"
  fi
else
  echo "Not pushing $COMMIT to $BRANCH (pass --push to push it)"
fi
