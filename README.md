# Tijao POS Frontend

Touch-first point-of-sale register for a single-outlet retail shop. A React + TypeScript single-page app and the only interface shop staff ever use; it talks to the Tijao POS Frappe backend (app `tijao_pos`) over `/api/method/tijao_pos.api.*`.

## Stack

- React 18 + TypeScript 5 + Vite 5
- TailwindCSS 3
- TanStack Query 5 (server state)
- React Router 6 (routing)
- Recharts (owner dashboard charts)
- Vitest + React Testing Library (tests)

## Requirements

- Node 22 (see `.nvmrc`) and Yarn

## Getting started

```bash
yarn install
yarn dev        # Vite dev server on :5173, proxied to the Frappe backend
```

`yarn dev` proxies `/api`, `/assets`, `/files`, `/private` to `http://localhost:8000` (session cookies forwarded). Override the target with the `FRAPPE_URL` env var.

## Scripts

| Command | Description |
|---|---|
| `yarn dev` | Vite dev server with a proxy to the backend |
| `yarn build` | Type-check, build, and copy `index.html` into the app's `www/pos.html` |
| `yarn preview` | Preview the production build locally |
| `yarn typecheck` | `tsc --noEmit` |
| `yarn test` | Run Vitest once |
| `yarn test:watch` | Run Vitest in watch mode |

## Build & serving

`yarn build` outputs to the backend app at `backend/frappe-bench/apps/tijao_pos/tijao_pos/public/frontend/`, then `scripts/copy-html.mjs` copies the built `index.html` to `www/pos.html`. Frappe serves the SPA at `/pos`; a `website_route_rules` catch-all keeps deep links working.

## Structure

```
src/
├── components/   Layout, Receipt, CashCounter, Toast, ErrorBoundary, ui
├── hooks/        useAuth, useHotkeys, useOnline, queries
├── lib/          api (typed client), cart, format, types, storage, salesQueue
├── pages/        Login, Sell, Stock, Receive, Count, Shift, Sales, Summary, Settings
└── test/         Vitest setup
```

## Screens

- **Login** — username/password with clear errors.
- **Sell** — product tiles, cart (+/−), Cash / M-Pesa, change due, printable 58/80 mm receipt.
- **Stock** — levels with bulk/loose split, low-stock highlights, search.
- **Receive delivery** — bulk + loose quantities, optional cost, review → confirm (owner).
- **Stock count** — count what is on the shelf; the owner approves or rejects (maker-checker).
- **Shift** — open/close the cash-drawer shift, pay-outs, blind close (owner sees totals).
- **Sales** — recent sales with reprint and void (void is owner-only).
- **Summary** — today/week/month cards, payment split, profit, top items, daily chart (owner).
- **Settings / Import** — upload master-data Excel, dry-run, import (owner).

## Auth & API

- Session cookies via `POST /api/method/login`, then `tijao_pos.api.auth.me`.
- `X-Frappe-CSRF-Token` on every POST; logout via `/api/method/logout`.
- `lib/api.ts` is a typed client that unwraps Frappe's `{message: ...}` envelope, classifies errors (`network/auth/forbidden/notfound/server`) and surfaces short human messages (never tracebacks).

## Resilience

- Offline state ("no connection — sale not saved"); a sale is only shown as done when the server confirms it.
- Retries reuse the same `client_ref`, so they cannot double-post.
- Product tiles are cached for fast rendering.
- `lib/salesQueue.ts` defines the `SalesQueue` interface (`OnlineSalesQueue` today) as the seam for future offline queuing.

## Testing

```bash
yarn test            # Vitest + React Testing Library (cart maths, payment flow, ui)
```

A Playwright smoke test (login → sell → receipt) runs against a dev site when available.
