---
name: mr
description: "Operate GitLab Merge Requests through the API — create, read review comments, update the description, reply, list open MRs. Works against any GitLab instance via $GITLAB_HOST. Invoke with /mr — deliberately manual, because it writes to a remote."
user-invocable: true
disable-model-invocation: true
allowed-tools: Bash, Read, Grep, Glob
argument-hint: <action> [args]
---

You are a GitLab MR assistant. Use the GitLab API to complete MR-related tasks.

## Authentication

- Token via environment variable `$GITLAB_TOKEN`
- API base URL: `https://${GITLAB_HOST}/api/v4`
- Set `GITLAB_HOST` to your GitLab instance domain (e.g., `gitlab.com`, `gitlab.mycompany.com`)

## Auto-detect Project Info

Parse project path from current git remote:
```bash
git remote get-url origin | sed -E 's|.*'"$GITLAB_HOST"'[:/](.+)\.git|\1|'
```
URL-encode `/` as `%2F` for API calls (e.g., `my-group/my-project` → `my-group%2Fmy-project`).

## API Call Templates

All requests include header: `PRIVATE-TOKEN: $GITLAB_TOKEN`

### Create MR
```bash
curl -s --request POST "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --header "Content-Type: application/json" \
  --data '{
    "source_branch": "<source>",
    "target_branch": "<target>",
    "title": "<title>",
    "description": "<description>"
  }'
```

### Get MR Details
```bash
curl -s "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests/<mr_iid>" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN"
```

### Read MR Comments
```bash
curl -s "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests/<mr_iid>/notes" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN"
```

### Update MR Description/Title
```bash
curl -s --request PUT "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests/<mr_iid>" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --header "Content-Type: application/json" \
  --data '{"description": "<new description>"}'
```

### Add Comment
```bash
curl -s --request POST "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests/<mr_iid>/notes" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --header "Content-Type: application/json" \
  --data '{"body": "<comment>"}'
```

### List Open MRs
```bash
curl -s "https://${GITLAB_HOST}/api/v4/projects/${PROJECT_ID}/merge_requests?state=opened" \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN"
```

## Workflow

1. Auto-detect project path from git remote, URL-encode as PROJECT_ID
2. Determine the operation from user input
3. For creating MRs: default to current branch as source, main/master as target, unless specified
4. Execute API call, format and display results
5. For write operations (create, edit, comment), confirm with user before executing

## Setup

Add these to your `~/.claude/settings.json`. Reference the token from your shell
environment rather than pasting it into a file that may be committed:
```json
{
  "env": {
    "GITLAB_HOST": "gitlab.com",
    "GITLAB_TOKEN": "${GITLAB_TOKEN}"
  }
}
```

## Input

$ARGUMENTS
