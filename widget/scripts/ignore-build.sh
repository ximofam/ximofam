#!/bin/sh
# Vercel Ignored Build Step (runs in the project root: widget/).
# Exit 0 = skip the build, exit 1 = continue the build.
# Vercel treats any other exit code as a build error, so git failures are
# always mapped to exit 1 instead of leaking codes like 128.

prev="${VERCEL_GIT_PREVIOUS_SHA:-}"

# First deployment of the branch, or no previous deployment information.
if [ -z "$prev" ]; then
  exit 1
fi

if git cat-file -e "${prev}^{commit}" 2>/dev/null; then
  # Skip only when widget/ is unchanged since the last successful deployment.
  if git diff --quiet "$prev" HEAD -- . 2>/dev/null; then
    exit 0
  fi
  exit 1
fi

# VERCEL_GIT_PREVIOUS_SHA is outside Vercel's shallow clone (depth 10),
# typically because many root-README-only commits were skipped since the last
# successful build. Compare against the oldest commit(s) still available.
roots=$(git rev-list --max-parents=0 HEAD 2>/dev/null)
if [ -z "$roots" ]; then
  exit 1
fi

for base in $roots; do
  if ! git diff --quiet "$base" HEAD -- . 2>/dev/null; then
    exit 1
  fi
done

exit 0
