#!/bin/bash

echo "[]" > markdownlint-cli2-codequality.json


# if CI_MERGE_REQUEST_SOURCE_PROJECT_PATH matches the current project, then it's not a fork
# if CI_PROJECT_ID matches the current project and CI_PIPELINE_SOURCE is not from a merge request, then it is not a fork
if [ "${CI_MERGE_REQUEST_SOURCE_PROJECT_PATH:-}" = "gitlab-com/content-sites/handbook" ] || ([ "${CI_PROJECT_ID:-}" = "42817607" ] && [ "${CI_PIPELINE_SOURCE:-}" != "merge_request_event" ]); then
    BRANCH_POINT=$(git merge-base origin/$CI_MERGE_REQUEST_TARGET_BRANCH_NAME origin/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME)
    MODIFIED_MARKDOWN_CONFIG=$(git diff --name-only --diff-filter=d $BRANCH_POINT origin/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME | grep 'markdownlint-cli2.jsonc')
    MODIFIED_MD_FILES=$(git diff --name-only --diff-filter=d $BRANCH_POINT origin/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME | grep '\.md$')
elif [ -n "${CI_PROJECT_ID:-}" ]; then
    # assume otherwise it's a fork
    git fetch origin $CI_MERGE_REQUEST_TARGET_BRANCH_NAME
    
    # Try to access the fork with authentication
    FORK_URL_WITH_TOKEN=$(echo "${CI_MERGE_REQUEST_SOURCE_PROJECT_URL}" | sed "s|https://|https://gitlab-ci-token:${CI_JOB_TOKEN}@|")
    
    if git ls-remote "${FORK_URL_WITH_TOKEN}" >/dev/null 2>&1; then
        echo "✓ Fork accessible - using direct source branch comparison"
        git remote add fork "${FORK_URL_WITH_TOKEN}"
        git fetch fork $CI_MERGE_REQUEST_SOURCE_BRANCH_NAME
        BRANCH_POINT=$(git merge-base origin/$CI_MERGE_REQUEST_TARGET_BRANCH_NAME fork/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME)
        MODIFIED_MARKDOWN_CONFIG=$(git diff --name-only $BRANCH_POINT fork/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME | grep 'markdownlint-cli2.jsonc')
        MODIFIED_MD_FILES=$(git diff --name-only $BRANCH_POINT fork/$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME | grep '\.md$')
        printf "CI_MERGE_REQUEST_TARGET_BRANCH_NAME: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME\nCI_MERGE_REQUEST_SOURCE_PROJECT_URL: $CI_MERGE_REQUEST_SOURCE_PROJECT_URL\nCI_MERGE_REQUEST_SOURCE_BRANCH_NAME: $CI_MERGE_REQUEST_SOURCE_BRANCH_NAME\nBRANCH_POINT: $BRANCH_POINT\n"
        echo "MODIFIED_MD_FILES: $MODIFIED_MD_FILES"
    else
        echo "⚠ Fork not accessible - using merge ref comparison (current checkout vs target)"
        # Current checkout is already the merge result, compare against target branch
        BRANCH_POINT=$(git merge-base origin/$CI_MERGE_REQUEST_TARGET_BRANCH_NAME HEAD)
        MODIFIED_MARKDOWN_CONFIG=$(git diff --name-only $BRANCH_POINT HEAD | grep 'markdownlint-cli2.jsonc')
        MODIFIED_MD_FILES=$(git diff --name-only $BRANCH_POINT HEAD | grep '\.md$')
        printf "CI_MERGE_REQUEST_TARGET_BRANCH_NAME: $CI_MERGE_REQUEST_TARGET_BRANCH_NAME\nUsing merge ref approach - fork not accessible\nBRANCH_POINT: $BRANCH_POINT\n"
        echo "MODIFIED_MD_FILES: $MODIFIED_MD_FILES"
    fi
elif [ -n "$1" ]; then
    # if $1 exists, locally specified a branch to check against
    if [[ -z ${STARTING_COMMIT+x} ]]; then
      STARTING_COMMIT="main..."
    fi

    MODIFIED_MARKDOWN_CONFIG=$(git diff --name-only --diff-filter=d ${STARTING_COMMIT}$1 | grep 'markdownlint-cli2.jsonc')
    MODIFIED_MD_FILES=$(git diff --name-only --diff-filter=d ${STARTING_COMMIT}$1 | grep '\.md$')
else
    echo "No branch specified. If testing locally, specify source branch to check against main."
    exit 1
fi

## lint all files if markdownlint config changes, otherwise only lint changed markdown files
if [ -n "$MODIFIED_MARKDOWN_CONFIG" ]; then
  echo "Markdown config file changed, running full markdown linting..."
  markdownlint-cli2 "content/**/*.md"
elif [ -n "$MODIFIED_MD_FILES" ]; then
  echo "Running linting only on modified markdown files..."
  markdownlint-cli2 $MODIFIED_MD_FILES
else
  echo "No Markdown files to lint."
fi
