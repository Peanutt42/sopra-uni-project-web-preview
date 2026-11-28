#!/usr/bin/env bash

set -euo pipefail

PREVIEW_REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if (( $# != 2 )); then
	echo "Usage: $0 [SPRINT_NR] [SOPRA_PROJECT_DIR]" >&2
	exit 1
fi

SPRINT_NR=$1
SOPRA_PROJECT_DIR=$2

cd "${SOPRA_PROJECT_DIR}"

GIT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
GIT_COMMIT_SHORT_HASH=$(git rev-parse --short=8 HEAD)
GIT_COMMIT_FULL_HASH=$(git rev-parse HEAD)
GIT_COMMIT_MESSAGE=$(git show --pretty=format:"%B" --no-patch | head -n 1)
GIT_COMMIT_DATE=$(git show --no-patch --format=%cD)
GIT_COMMIT_TIMESTAMP=$(git show --no-patch --format=%ct)

echo "Summary of commit:"
echo "    branch:            ${GIT_BRANCH}"
echo "    commit short hash: ${GIT_COMMIT_SHORT_HASH}"
echo "    commit full hash:  ${GIT_COMMIT_FULL_HASH}"
echo "    commit message:    ${GIT_COMMIT_MESSAGE}"
echo "    commit date:       ${GIT_COMMIT_DATE}"
echo "    sprint:            ${SPRINT_NR} (supplied by cli arg)"

echo "Building wasm module..."
trunk build ./crates/web/index.html --release --public-url "./"

PREVIEW_DIST_DIR="${PREVIEW_REPO_DIR}/public/previews/${GIT_COMMIT_SHORT_HASH}/"
mkdir -p "${PREVIEW_DIST_DIR}"
cp ./dist/* "${PREVIEW_DIST_DIR}"



CONTEXT_FILE="${PREVIEW_REPO_DIR}/src/handlebars_context.json"
echo "Adding to ${CONTEXT_FILE}..."

TMP_FILE=$(mktemp)
trap 'rm -f "${TMP_FILE}"' EXIT

jq \
	--arg shortHash "${GIT_COMMIT_SHORT_HASH}" \
	--arg fullHash "${GIT_COMMIT_FULL_HASH}" \
	--arg msg "${GIT_COMMIT_MESSAGE}" \
	--arg date "${GIT_COMMIT_DATE}" \
	--arg branch "${GIT_BRANCH}" \
	--arg sprint "${SPRINT_NR}" \
	--argjson ts "${GIT_COMMIT_TIMESTAMP}" \
	'
	# timestamp of an entry; old entries without one fall back to parsing commitDate (midnight UTC)
	def ts: .commitTimestamp // (.commitDate | strptime("%A, %B %d, %Y") | mktime);

	# replace any existing entry for this commit, then add the new one
	.previews |= (
		map(select(.commitFullHash != $fullHash)) + [{
			commitShortHash: $shortHash,
			commitFullHash: $fullHash,
			commitMsg: $msg,
			commitDate: $date,
			commitTimestamp: $ts,
			branchName: $branch,
			sprint: $sprint
		}]
	)
	# newest first
	| .previews |= sort_by(ts) | .previews |= reverse
	# "latest" only on the first entry
	| .previews |= (map(del(.latest)) | if length > 0 then .[0].latest = true else . end)
	' "${CONTEXT_FILE}" > "${TMP_FILE}"

mv "${TMP_FILE}" "${CONTEXT_FILE}"
trap - EXIT

echo "Done. Preview added for ${GIT_COMMIT_FULL_HASH} at ./public/previews/${GIT_COMMIT_SHORT_HASH}/"
echo "Will be available at https://sopra.peternhennig.de/previews/${GIT_COMMIT_SHORT_HASH}/"
