# OPS-58: the feed digest with a taste-learning loop

As the operator, I want a daily digest of the feed that has learned my taste, so that reading is a short list worth opening instead of 208 feeds worth of scrolling.

**Status**: planned (build order 2 per the n8n ideas ranking; the content-digest exception to bad-news-only: content is the product, not noise)

## The shape (design carried from the retired ideas record, 2026-11-28)

- FreshRSS (postgres, 208 feeds) -> an AI agent scores unreads against a preference profile stored as data (a small postgres table of liked + muted topics with weights) -> the top N post to campfire, each item carrying more-like-this / less-like-this links (n8n webhooks -- no bot framework).
- Clicks update the profile; the next day's prompt reads it.
- Weekly self-summarization keeps the profile bounded.
- Honest limits on record: this is prompt-context learning, not a trained recommender -- it sharpens for weeks, then plateaus.
- Feed content is public news, so the OpenRouter round-trip is acceptable here (unlike the repair loop's diagnostics; OPS-48 answers that one on-LAN someday).

## Acceptance criteria

- [ ] The workflow runs daily; an empty score posts nothing
- [ ] The taste profile is data (the table), inspectable, bounded by the weekly summarization
- [ ] The more/less links work from campfire (webhook in, profile updated)
