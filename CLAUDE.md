# Bitcoinomist CMS

## Project Overview
CLI-powered CMS workflow for publishing articles to [bitcoinomist.io](https://www.bitcoinomist.io). Uses Claude Code skills to automate content publishing via the site's API.

## Stack
- **CMS API**: `https://www.bitcoinomist.io/api/cms/`
- **Database**: Supabase (Postgres) + Prisma
- **Content**: Strapi headless CMS
- **Credentials**: Stored in `.env` (never hardcode or commit)

## Skills
- **post-article**: Publishes an article to the Bitcoinomist CMS. Handles login, image upload, slug validation, preview, and publishing. Use with `/post-article [json-data]`.

## Environment
- All credentials live in `.env` at project root
- Never commit `.env` or expose keys in output
- Session cookies stored temporarily in `/tmp/cms-session.txt` and cleaned up after use

## API Categories
| Category | URL Path |
|----------|----------|
| `latest` | `/latest-news/{slug}` |
| `topStories` | `/top-stories/{slug}` |
| `pricePrediction` | `/price-predictions/{slug}` |
| `deepDive` | `/deep-dives/{slug}` |

## Rules
- Never modify or delete existing articles — only create
- Never rewrite, rephrase, or modify article content — publish as-is
- Always confirm with user before publishing
- Always use `python3 json.dumps` to build JSON payloads
- Never expose credentials or session tokens in output
