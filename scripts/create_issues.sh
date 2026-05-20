#!/bin/bash
# Run this ONCE after pushing the repo to GitHub
# Usage: GITHUB_TOKEN=your_token ./scripts/create_issues.sh owner/repo

REPO=$1
TOKEN=$GITHUB_TOKEN

if [ -z "$REPO" ] || [ -z "$TOKEN" ]; then
  echo "Usage: GITHUB_TOKEN=xxx ./scripts/create_issues.sh owner/repo"
  exit 1
fi

BASE="https://api.github.com/repos/$REPO/issues"
H=(-H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -H "Accept: application/vnd.github+json")

echo "Creating issues in $REPO..."

# 1. Critical security bug
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "SQL injection vulnerability in /user/:id endpoint",
  "body": "The `/user/:id` endpoint directly interpolates user input into SQL queries without parameterization.\n\n```js\nconst query = `SELECT * FROM users WHERE id = ${req.params.id}`;\n```\n\nThis allows an attacker to execute arbitrary SQL. For example:\n`GET /user/1 OR 1=1--` would dump the entire users table.\n\n**Impact:** Full database compromise\n**Affected file:** `src/api.js` line 14\n\n**Fix:** Use parameterized queries or an ORM."
}' > /dev/null && echo "✓ Issue 1: SQL injection (security/critical)"

sleep 1

# 2. Performance bug
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "findDuplicates() is O(n²) — causes timeout on large arrays",
  "body": "The `findDuplicates` function in `src/utils.js` uses a nested loop making it O(n²).\n\nOn arrays with 10,000+ elements this takes >2s and blocks the event loop.\n\n**Reproduction:**\n```js\nconst big = Array.from({length: 50000}, (_, i) => i % 1000);\nconsole.time(\"dup\");\nfindDuplicates(big); // ~8 seconds\nconsole.timeEnd(\"dup\");\n```\n\n**Fix:** Use a Set for O(n) lookup instead of nested includes()."
}' > /dev/null && echo "✓ Issue 2: Performance O(n²) (bug/medium)"

sleep 1

# 3. Logic bug
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "retry() function does not actually retry — always executes once",
  "body": "The `retry(fn, times)` utility in `src/utils.js` is supposed to retry a function on failure, but the current implementation just calls `fn()` once:\n\n```js\nfunction retry(fn, times = 3) {\n  return fn(); // BUG: no retry logic\n}\n```\n\nThis means any network call wrapped in retry() will fail permanently on the first error.\n\n**Expected behavior:** If `fn()` throws, it should be called up to `times` more times before re-throwing."
}' > /dev/null && echo "✓ Issue 3: retry() logic bug (bug/high)"

sleep 1

# 4. Memory leak
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "Memory leak: request log array grows unboundedly",
  "body": "In `src/api.js`, every incoming request is pushed into a module-level `requests` array that is never trimmed or cleared:\n\n```js\nconst requests = [];\napp.use((req, _res, next) => { requests.push({...}); next(); });\n```\n\nIn production with ~1000 req/min, this will consume ~50MB/hour and eventually crash the process.\n\n**Fix:** Cap the array at last N entries, or use a ring buffer / proper metrics system (Prometheus, Datadog)."
}' > /dev/null && echo "✓ Issue 4: Memory leak (bug/high)"

sleep 1

# 5. Missing validation — security
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "Payment endpoint accepts negative amounts — allows reverse charges",
  "body": "The `/pay` endpoint has no input validation. Sending a negative `amount` will process successfully:\n\n```bash\ncurl -X POST /pay -d '"'"'{\"amount\": -500, \"card\": \"4111...\"}\n'"'"'\n# Returns: {\"success\": true, \"charged\": -500}\n```\n\nThis could be exploited to credit an attackers account.\n\n**Also missing:**\n- Card number format validation\n- Amount range limits\n- Currency validation\n- Rate limiting"
}' > /dev/null && echo "✓ Issue 5: Missing payment validation (security/high)"

sleep 1

# 6. Feature request
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "Feature: Add request rate limiting to all API endpoints",
  "body": "Currently there is no rate limiting on any endpoint. A malicious client can send unlimited requests.\n\n**Proposed:** Use `express-rate-limit` middleware:\n\n```js\nconst rateLimit = require(\"express-rate-limit\");\napp.use(rateLimit({ windowMs: 60_000, max: 100 }));\n```\n\n**Priority:** Should be done before any public launch."
}' > /dev/null && echo "✓ Issue 6: Rate limiting feature request"

sleep 1

# 7. Docs issue
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "No API documentation — impossible to onboard new developers",
  "body": "There is currently no API documentation. New developers joining the team have no way to understand the endpoints, expected request/response shapes, or error codes.\n\n**Request:** Add either:\n1. OpenAPI/Swagger spec\n2. Postman collection\n3. README section documenting each endpoint\n\nMinimum viable doc for each endpoint:\n- Method + path\n- Request body schema\n- Response schema\n- Possible errors"
}' > /dev/null && echo "✓ Issue 7: Missing docs (question/low)"

sleep 1

# 8. Question
curl -s -X POST "$BASE" "${H[@]}" -d '{
  "title": "Question: Should we use a message queue for payment processing?",
  "body": "Currently payments are processed synchronously in the HTTP request/response cycle. If the payment provider is slow, our API becomes slow.\n\n**Question for the team:** Should we move to async processing with a queue (Redis/BullMQ/SQS)?\n\nPros: Better resilience, retry handling, decoupling\nCons: More infrastructure, delayed responses\n\nWould love input from anyone who has done this before."
}' > /dev/null && echo "✓ Issue 8: Architecture question"

echo ""
echo "Done! 8 issues created. Now open AEGIS → Issues page → click AI Triage on each."
