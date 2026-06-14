# Checkmate Interview Prep — Wed June 17 (submit Tue June 16 night)

**This file stays OUT of the submitted repo.** The repo is `~/Code/checkmate`
(4 commits, 11 green specs, verified via fresh clone). Still TODO for you:
create the GitHub repo and `git push` before Tuesday night.

## Quick architecture recap (what you "wrote")

- `app/models/menu.rb` — `Menu::Item` is a Ruby 3.2+ `Data.define` value object;
  frozen `ITEMS` hash keyed by id; `Menu.find(id)` returns nil for unknown ids.
- `app/services/prep_scheduler.rb` — `PrepScheduler.schedule(line_preps)` greedy
  assignment, ties → station 1, returns `{estimated_prep_seconds:, prep_schedule:}`
  with the schedule `sort_by { -load }` (programmatic sort — explicit eval criterion).
- `app/controllers/orders_controller.rb` — manual validation with indexed error
  messages (`items[2].qty …`), integer-cents math, `(subtotal * 0.10).round`,
  responds 201.
- No database at all (`--skip-active-record`): the prompt said "hard-code this
  menu in your code," and 60 minutes doesn't buy a migration + seeds.

## Their README has a bug — great talking point

The example payload (2× Cheeseburger, 1× Fries, 1× Milkshake) sums to **2696¢**
by their own menu, but the example shows 2297 (= 899×2 + 499 — they forgot the
fries). The prep numbers DO match (180/135). It says "values will vary," and the
repo README politely notes the discrepancy. If asked, walk through the math.

Related fun fact: **a subtotal of exactly 2000¢ is unreachable** — every price
ends in 99, so k items sum to ≡ 99k (mod 100); hitting a round number needs 100
items. The `>=` boundary is still implemented and unit math is tested around it.

## Deliberately minimal — expect (and welcome) these questions

1. **"Why no Order model / persistence?"** → POST /order persists nothing.
   Production: an `Order`/`LineItem` AR model, idempotency key header so kiosk
   retries don't double-charge, menu in DB with price snapshots on the line item.
2. **"Is greedy optimal?"** → No. Their spec *mandates* greedy in request order,
   so it's deterministic, but makespan-optimal is partition (NP-hard in general,
   DP-feasible at this scale). LPT (sort lines descending, then greedy) is the
   classic 7/6-approximation. Example where request-order greedy loses:
   `[10, 10, 90]` → stations (100, 10), makespan 100; optimal is (90, 20) → 90.
3. **"What if there were N stations?"** → `STATION_COUNT` constant; the greedy
   already works for any N (`loads.index(loads.min)` generalizes as-is).
4. **"More discount types?"** → It's one inline conditional now; would extract
   a `Discount`/promotion strategy object or table once there's a second rule.
5. **"Error handling at scale?"** → Inline `render_error` per check; would move
   to `rescue_from` + custom error classes, or a schema validator (dry-validation)
   at the boundary.
6. **Why `qty.is_a?(Integer)`** → JSON `2.0` parses to Float and `"2"` is a
   String; both rejected. Strictness is a product decision — could coerce instead.
7. **Why 201 and not 200?** → "Creates an order" → 201 Created. Easy to defend,
   easy to change.

## Frontend hour prep (likely: build a kiosk UI against this API)

- **Tooling verified on this machine**: node 24.11 / npm 11.6; Vite React scaffold
  + build smoke-tested clean. `npm create vite@latest kiosk -- --template react`.
- **CORS — the classic live-coding stumble**: the API-only app will reject a
  browser fetch from the Vite dev server (5173). The fix is already half-staged:
  uncomment `gem "rack-cors"` in the Gemfile, `bundle`, then add
  `config/initializers/cors.rb`:
  ```ruby
  Rails.application.config.middleware.insert_before 0, Rack::Cors do
    allow do
      origins "*"
      resource "*", headers: :any, methods: [:get, :post, :options]
    end
  end
  ```
  (Alternative dodge: Vite `server.proxy`, or serve static HTML from `public/`.)
- **Likely UI shape**: menu list with qty steppers → POST /order on change or
  submit → show subtotal/discount/total (cents → dollars!) + prep schedule →
  surface the 400 `error` string inline.
- **Natural API extension to offer**: `GET /menu` so the client doesn't
  duplicate the hardcoded menu — a one-method controller, nice live add.
- State: plain `useState` with a `{item_id: qty}` map is plenty; don't reach
  for a store.

## Pre-interview checklist

- [ ] Push repo to GitHub (private? per their instructions) — **by Tue 6/16 PM**
- [ ] Re-run `bundle exec rspec` + the README curl on the morning of
- [ ] Skim Rails 8 notes: this app is Rails 8.1 (prompt asked 7+ — fine), API
      mode, no AR; know what `--skip-solid`/`--skip-kamal` skipped if asked
- [ ] Have `rack-cors` + initializer snippet within reach for the frontend hour
