# aegis-issues-test

Tests the **Issues page** in AEGIS — specifically AI triage.

## Setup
1. Push this repo to GitHub
2. Run the issue creation script:
   ```bash
   GITHUB_TOKEN=your_pat ./scripts/create_issues.sh your-username/aegis-issues-test
   ```
   This creates 8 pre-written issues covering: SQL injection, memory leak, logic bug, performance, validation, feature request, docs, and architecture question.

## What to Test in AEGIS Issues Page

| Issue | Click AI Triage → Expect |
|-------|--------------------------|
| SQL injection | type=`security`, priority=`critical`, labels=[security, sql-injection] |
| findDuplicates O(n²) | type=`performance`, priority=`medium` |
| retry() doesn't retry | type=`bug`, priority=`high` |
| Memory leak | type=`bug`, priority=`high` |
| Negative payment amounts | type=`security`, priority=`high` |
| Rate limiting request | type=`feature`, priority=`medium` |
| No API docs | type=`docs`, priority=`low` |
| Message queue question | type=`question`, priority=`low` |

## Different Outputs to See
- **Critical security:** Triage will suggest immediate fix, security label, hotfix branch
- **Performance:** Will recommend O(n) refactor approach
- **Docs:** Will give the lowest priority classification
- **Create a new issue** from AEGIS itself: click `+ NEW` in the UI
- **Close/reopen issues** directly from AEGIS without going to GitHub
