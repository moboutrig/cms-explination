---
name: post-article
description: Publish an article to the Bitcoinomist CMS
argument-hint: [json-data]
disable-model-invocation: false
---

# Post Article to Bitcoinomist CMS

Publish an article via the real CMS API at `https://www.bitcoinomist.io/api/cms/`.

All API calls use scripts in `.claude/skills/post-article/scripts/` that handle credentials internally. NEVER read `.env` directly — the scripts source it themselves.

## IMPORTANT: Input Required

This skill REQUIRES `$ARGUMENTS` to contain article data as valid JSON. If `$ARGUMENTS` is empty or not valid JSON, show the expected format below and STOP immediately. Do NOT run any scripts, do NOT log in, do NOT do anything else.

Expected format:
```json
{
  "title": "Article Title",
  "description": "Short description of the article",
  "content": "Full article content in HTML...",
  "category": "latest",
  "image": "/path/to/hero-image.jpg"
}
```

## Step 1: Parse Input

`$ARGUMENTS` must be valid JSON with article data. If empty or invalid, show the expected format above and STOP. Do not proceed to any other step.

## Step 2: Validate Fields

| Field | Type | Required | Validation |
|-------|------|----------|------------|
| title | string | YES | Non-empty |
| slug | string | auto | If missing, generate from title: lowercase, spaces to hyphens, remove special chars, max 80 chars |
| description | string | YES | Non-empty |
| content | string | YES | Non-empty |
| category | string | YES | Must be one of: `latest`, `topStories`, `pricePrediction`, `deepDive` |
| publishedAt | ISO 8601 | auto | Defaults to current UTC time |
| image | string | YES | Local file path to hero image — the CMS requires a hero image |

If any required field is missing or category is invalid, STOP and report which fields failed. Do NOT fill in missing content yourself.

## Step 3: Login

Only run this AFTER input is fully validated:

```bash
bash .claude/skills/post-article/scripts/cms-login.sh
```

Outputs `OK` on success. If it fails, STOP and report the error.

## Step 4: Upload Image

```bash
bash .claude/skills/post-article/scripts/cms-upload-image.sh "<slug>" "<image-path>"
```

Outputs the `publicUrl` on success. Save this URL for the article payload.

## Step 5: Check Slug Uniqueness

```bash
bash .claude/skills/post-article/scripts/cms-check-slug.sh "<slug>"
```

Outputs `OK` or `EXISTS`. If slug exists, append a random 4-char suffix and inform the user.

## Step 6: Show Preview and Publish

Show a brief preview, then proceed to publish immediately — do NOT ask for confirmation.

```
--- PUBLISHING ---
Title:        {title}
Slug:         {slug}
Category:     {category}
Content:      {word count} words
Live URL:     {see URL map below}
------------------
```

URL map for the live site:

| category | Live URL |
|----------|----------|
| `latest` | `https://www.bitcoinomist.io/latest-news/{slug}` |
| `topStories` | `https://www.bitcoinomist.io/top-stories/{slug}` |
| `pricePrediction` | `https://www.bitcoinomist.io/price-predictions/{slug}` |
| `deepDive` | `https://www.bitcoinomist.io/deep-dives/{slug}` |

## Step 7: Build JSON Payload

Use python3 to build the JSON payload file. NEVER manually construct JSON — content may contain quotes, newlines, and special characters.

```bash
python3 -c "
import json
data = {
    'slug': '<slug>',
    'title': '<title>',
    'description': '<description>',
    'category': '<category>',
    'publishedAt': '<publishedAt>',
    'imageUrl': '<publicUrl>',
    'content': '''<content>'''
}
with open('/tmp/cms-article.json', 'w') as f:
    json.dump(data, f)
print('OK')
"
```

## Step 8: Publish

```bash
bash .claude/skills/post-article/scripts/cms-publish.sh /tmp/cms-article.json
```

Outputs `SUCCESS id=<id> slug=<slug>` on success, or an error message on failure.

## Step 9: Report Result

If successful, show:
- Article ID and slug
- Live URL (from URL map)
- Published at timestamp

If failed, show the exact error.

## Step 10: Cleanup

```bash
bash .claude/skills/post-article/scripts/cms-cleanup.sh
rm -f /tmp/cms-article.json
```

Always clean up session cookie and temporary JSON file after publishing.

## Content Rule

The content is written by a specialized AI agent. It arrives ready to publish.
- NEVER rewrite, rephrase, summarize, or modify the title, description, or content
- ONLY validate that required fields are present and correctly formatted
- If a field is missing or invalid, STOP and report — do NOT fill it in yourself

## Security Rules

- NEVER read `.env` directly — all credential handling is done by scripts
- The user invoking `/post-article` with data IS the confirmation — publish without asking again
- NEVER modify or delete existing articles — this skill only CREATES
- NEVER expose credentials or session tokens in output shown to the user
- Always run cleanup after use
- If login fails or scripts are missing, STOP immediately
