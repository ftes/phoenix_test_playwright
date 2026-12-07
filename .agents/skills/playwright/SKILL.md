---
name: playwright
description: "Use when calling Playwright from PhoenixTest.Playwright, or checking the Playwright API it wraps."
metadata:
  managed-by: usage-rules
---

<!-- usage-rules-skill-start -->
## Additional References

### playwright

- [playwright](references/playwright/playwright.md)

## Searching Documentation

```sh
mix usage_rules.search_docs "search term" -p playwright
```

## Available Mix Tasks

- `mix playwright.cli` - Runs the Playwright CLI (show-trace, install --with-deps, codegen, ...)
- `mix playwright.codegen` - Records browser actions as Elixir code (Playwright's codegen)
- `mix playwright.install` - Installs the Playwright driver and browsers
- `mix playwright.merge_reports` - Merges the reports of mix test --partitions runs into one HTML or JSON report
- `mix playwright.show_report` - Serves an HTML report of Playwright.Test.HTMLFormatter and opens it
<!-- usage-rules-skill-end -->
