---
description: Audit the site against the launch checklist and report what's left
---

Audit `site/index.html` against `docs/launch-checklist.md`. Do not change any files.

1. List every remaining placeholder (`class="fill"`, `add #`, `add EIN`, `add email`, `add phone`, `add mailing`) with its line number.
2. Check `.env` (if present) for blank `TVG_EIN`, `TVG_EMAIL`, `TVG_PHONE`, `TVG_ADDRESS` and `TVG_FORM_ENDPOINT`. Report which are blank without printing their values.
3. Check that every `<img>` has non-empty alt text and that every file in `site/img/` is used and under 250 KB.
4. Check that every Donate call to action links to `#donate`, and that the payment URLs match the table in `CLAUDE.md` exactly.
5. Look for an og:image meta tag and a favicon.

Finish with a short table: checklist item | status (done / open / needs owner input). Then name the single most important open item.
