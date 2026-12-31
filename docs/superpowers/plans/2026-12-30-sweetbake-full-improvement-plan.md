# SweetBake Full-Stack Improvement Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `subagent-driven-development` or `executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Systematically audit, harden, polish (to modern iOS HIG standards), and verify both `sweetbake-app` (Expo/React Native) and `SweetBake` (native SwiftUI + Widgets) alongside `firestore.rules` — applying every relevant installed skill one by one without introducing regressions.

**Architecture:** All changes happen in an isolated git worktree (`using-git-worktrees`) branched from `main`. Work proceeds strictly from zero-risk read-only audits (`firebase-security-rules-auditor`, `impeccable`) to automated test coverage (`test-driven-development`), targeted backend/security hardening (`firestore-rules-creation`, `firebase-firestore`, `firebase-auth-basics`, `firebase-crashlytics`), iOS HIG visual & interaction polish (`impeccable`, `frontend-design`, `xcode-project-setup`), web/a11y/performance verification (`a11y-debugging`, `chrome-devtools`, `debug-optimize-lcp`, `memory-leak-debugging`), and final gatekeeping (`requesting-code-review`, `verification-before-completion`, `finishing-a-development-branch`).

**Tech Stack:**
- `sweetbake-app/`: Expo ~58.0.22, React 19.3.0, React Native 0.88.1, TypeScript ~6.0.3, Firebase ^13.2.0
- `SweetBake/`: SwiftUI, WidgetKit, Firebase iOS SDK
- Backend: Cloud Firestore + Firebase Auth (`firestore.rules`, `firebase.json`)

**Spec:** User request — apply all relevant installed skills step-by-step to improve every aspect of SweetBake according to the latest iOS app styles, keeping it bug-free and glitch-free.

## Global Constraints

- Work on dedicated feature branch `feat/sweetbake-improvement` (created from `58b455f`); `main` stays untouched until Step 15. *(Note: `git worktree add` hit iCloud Drive `mmap` cancellation, so a branch checkout is used instead.)*
- Preserve existing Firestore document schemas, calculation formulas (`Balance Due = max(0, quotedPrice + deliveryFee - downPayment)`), and multi-flavor order selection (`2da68dd`).
- **Firestore rules decision (Step 4 — Option B):** Keep rules compatible with current unauthenticated usage while tightening validation (delivery fee + `downPayment` cap, 300-char Instagram URL limit, remove dead `isValidStringList`, enforce `createdAt`/`userId` immutability on update, tighten ISO date regex, allow optional `requirementId` on expenses). Do **not** lock out unauthenticated devices yet.
- Keep light pastel brand aesthetic (`userInterfaceStyle: "light"` in `sweetbake-app/app.json`) aligned with modern iOS HIG (safe areas, Dynamic Type, 44×44pt minimum tap targets, `tabular-nums`, ambient shadows + hairline borders, crisp haptics, memoized lists).
- Author or edit `firestore.rules` ONLY via the `firestore-rules-author` subagent (per `firestore-rules-creation` skill policy).
- Every behavioral change requires verification output before claiming completion.
- Run `task-observer` logging for any recurring friction, corrections, or workflow improvements noticed during execution.

## Review Focus

1. **Checklist undo ↔ expense sync drift:** Toggling a completed checklist item back to undone must remove its linked expense from state, local storage, root `/expenses`, and `order.expenses` without deleting unrelated items that happen to share a title.
2. **Delivery fee & multi-flavor totals:** Orders with `deliveryFee = 0`, missing `deliveryFee`, `downPayment > quotedPrice + deliveryFee`, or multiple flavors must never produce `NaN`, negative balances, or mismatched clipboard messages.
3. **Instagram URL edge cases:** `parseInstagramInput` must handle full URLs with query params (`?igsh=...`), trailing slashes, `@username`, plain usernames, and empty strings without crashing or breaking deep links.
4. **Offline cold start & Firestore race conditions:** App startup with empty/corrupt AsyncStorage or slow Firestore listeners must never overwrite newer local edits with stale snapshots or crash on `undefined` fields.
5. **iOS layout & interaction glitches:** Modals (`OrderModal`, `AuthModal`), `DateTimePicker`, swipe/press targets, and keyboard avoidance on small vs. large iPhones must not clip text, overlap the home indicator, or drop frames during tab switches and `FlatList` scrolling.

---

## Execution Map (Skill-by-Skill Order)

| Phase | Skill(s) | Risk | Primary Target |
| --- | --- | --- | --- |
| 0 | `using-git-worktrees` | None | Isolate work from `main` |
| 1 | `firebase-security-rules-auditor` | Zero (read-only) | `firestore.rules` |
| 2 | `impeccable` (audit/critique) | Zero (read-only) | `sweetbake-app/src/` + `SweetBake/Views/` |
| 3 | `brainstorming` | Zero (read-only) | Triage audit findings into scoped fixes |
| 4 | `test-driven-development` | Low | Core logic & edge-case tests in `sweetbake-app/` |
| 5 | `firestore-rules-creation` (`firestore-rules-author`) | Medium | `firestore.rules` |
| 6 | `firebase-firestore` & `firebase-auth-basics` | Medium | `src/services/firestore.ts`, `auth.ts`, `storage.ts`, `App.tsx` |
| 7 | `impeccable` + `frontend-design` (iOS polish) | Low–Medium | Theme, typography, spacing, haptics, empty states, motion |
| 8 | `systematic-debugging` | Low | Resolve any bugs/warnings from audit & tests |
| 9 | `xcode-project-setup` & `firebase-crashlytics` | Medium | `SweetBake/` & `sweetbake-app/ios/` (optional add-on) |
| 10 | `a11y-debugging`, `chrome-devtools`, `debug-optimize-lcp`, `memory-leak-debugging` | Zero (profiling) | Expo Web runtime verification |
| 11 | `verification-before-completion` | Zero | TypeScript, tests, build sanity check |
| 12 | `requesting-code-review` & `receiving-code-review` | Zero | Full branch review & fixes |
| 13 | `finishing-a-development-branch` | Low | Merge/PR decision back to `main` |

---

### Task 1: Isolate the Workspace (`using-git-worktrees`)

**Files:**
- Workspace branch: `feat/sweetbake-full-improvement` (created outside `main`)

- [ ] **Step 1: Verify clean git state on `main`**
  Run: `git status && git log -n 3 --oneline`
  Expected: clean working tree at `2da68dd` (or latest pulled commit).
- [ ] **Step 2: Create an isolated git worktree**
  Create a worktree on branch `feat/sweetbake-full-improvement` following `using-git-worktrees`.
- [ ] **Step 3: Confirm `node_modules` and toolchain availability**
  Run: `node -v && npm -v` inside the worktree's `sweetbake-app/` directory.

---

### Task 2: Read-Only Security Audit (`firebase-security-rules-auditor`)

**Files:**
- Read: `firestore.rules`
- Create (optional report): `docs/audits/YYYY-MM-DD-firestore-audit.md`

- [ ] **Step 1: Audit `firestore.rules` with `firebase-security-rules-auditor`**
  Check authentication gates, ownership checks (`hasOnly` / field allowlists), create vs. update consistency, type validation, string/array size limits, and any open/permissive wildcards across `orders`, `requirements`, `expenses`, and user collections.
- [ ] **Step 2: Document findings ranked by severity (Critical / High / Medium / Low)**
  Include exact rule line numbers and concrete exploit/failure scenarios. Do **not** edit `firestore.rules` yet.

---

### Task 3: Read-Only iOS UI/UX Audit (`impeccable`)

**Files:**
- Read:
  - `sweetbake-app/src/theme/index.ts`
  - `sweetbake-app/src/screens/DashboardScreen.tsx`
  - `sweetbake-app/src/screens/CalendarScreen.tsx`
  - `sweetbake-app/src/screens/FinancialSheetScreen.tsx`
  - `sweetbake-app/src/screens/BusinessNeedsScreen.tsx`
  - `sweetbake-app/src/screens/DirectoryScreen.tsx`
  - `sweetbake-app/src/components/OrderModal.tsx`
  - `sweetbake-app/src/components/OrderRow.tsx`
  - `sweetbake-app/src/components/AuthModal.tsx`
  - `SweetBake/Theme/Theme.swift` and `SweetBake/Views/**/*.swift`
- Create (optional report): `docs/audits/YYYY-MM-DD-ios-ux-audit.md`

- [ ] **Step 1: Run `impeccable` critique/audit on every primary screen**
  Evaluate against modern iOS HIG:
  - Visual hierarchy, spacing rhythm, card elevation, and grouping (inset grouped style).
  - Typography scale & readability (avoid sub-11pt micro-labels; align font weights).
  - Tap target sizing (minimum 44×44pt), hitSlop on icons/checkboxes/delete buttons.
  - Safe area insets, keyboard avoidance (`KeyboardAvoidingView` + scroll behavior), and sheet presentation glitches.
  - Empty states, loading states, error states, and optimistic feedback.
  - Motion & haptics consistency (`haptics.ts` / `HapticManager.swift`) without layout jank.
- [ ] **Step 2: Cross-check visual parity between `sweetbake-app` and `SweetBake`**
  Note any mismatched colors, terminology, status pill styles, or missing states.

---

### Task 4: Prioritize & Lock Scope (`brainstorming`)

**Files:**
- Read: audit reports from Tasks 2 and 3

- [ ] **Step 1: Group findings into Must-Fix / High-Impact Polish / Nice-to-Have**
  Separate security/correctness bugs (do first) from visual/UX upgrades (do second) and optional additions like Crashlytics (confirm before adding dependencies).
- [ ] **Step 2: Confirm scope before editing code**
  Present any breaking or dependency-adding decisions for explicit user approval.

---

### Task 5: Add Test Harness & Pin Core Business Logic (`test-driven-development`)

**Files:**
- Modify: `sweetbake-app/package.json` (add `"test"` script using Node's built-in test runner or lightweight TS runner with zero bloat)
- Extract/Test pure helpers if currently inline:
  - `sweetbake-app/src/utils/calculations.ts` (if balance/delivery/profit helpers are duplicated across `OrderRow.tsx`, `OrderModal.tsx`, `FinancialSheetScreen.tsx`, `notifications.ts`)
  - `sweetbake-app/src/utils/__tests__/calculations.test.ts`
  - `sweetbake-app/src/utils/__tests__/instagram.test.ts`
  - `sweetbake-app/src/utils/__tests__/expenses.test.ts`

- [ ] **Step 1: Write failing tests covering the Review Focus items**
  - Balance due with `deliveryFee` present, `0`, missing, and overpayment (`downPayment > total`).
  - Clipboard summary message formatting with and without delivery fee + multiple flavors.
  - `parseInstagramInput` for full URL, URL with query params, trailing slash, `@handle`, plain username, and empty string.
  - Financial sheet filtering (`All`, `Income`, `Expenses`) and checklist-undone expense removal (verifying unrelated items with identical titles are preserved if matched by ID).
- [ ] **Step 2: Run tests to verify initial failure**
  Run: `npm test` in `sweetbake-app/`
  Expected: FAIL until helpers/fixes are in place.
- [ ] **Step 3: Implement minimal shared pure helpers (no behavior drift)**
  Keep exact existing formulas and export clean typed functions.
- [ ] **Step 4: Run tests to verify pass**
  Run: `npm test`
  Expected: PASS.
- [ ] **Step 5: Commit**
  `git commit -m "test: pin core calculations, instagram parsing, and expense filtering"`

---

### Task 6: Harden Firestore Security Rules (`firestore-rules-creation` via `firestore-rules-author`)

**Files:**
- Modify: `firestore.rules` (delegated strictly to the `firestore-rules-author` subagent)

- [ ] **Step 1: Delegate rules edits to `firestore-rules-author`**
  Pass the exact findings from Task 2 and require least-privilege auth checks, strict field validation, create/update parity, and safe size bounds without breaking any existing app queries.
- [ ] **Step 2: Verify rules diff matches app operations**
  Cross-check every read/write in `sweetbake-app/src/services/firestore.ts` and `SweetBake/Utilities/FirebaseManager.swift` against the updated rules.
- [ ] **Step 3: Commit**
  `git commit -m "security: harden firestore rules per audit"`

---

### Task 7: Strengthen Data Sync, Auth & Offline Resilience (`firebase-firestore`, `firebase-auth-basics`)

**Files:**
- Modify: `sweetbake-app/src/services/firestore.ts`
- Modify: `sweetbake-app/src/services/storage.ts`
- Modify: `sweetbake-app/src/services/auth.ts`
- Modify: `sweetbake-app/App.tsx`

- [ ] **Step 1: Fix any checklist ↔ expense ID linkage bugs**
  Ensure checklist-created expenses store a deterministic/linked `requirementId` (optional backward-compatible field) so unchecking removes **only** the exact expense created by that requirement, never colliding on duplicate titles.
- [ ] **Step 2: Guard AsyncStorage & Firestore listeners against stale/corrupt data**
  Validate parsed JSON arrays, handle empty cloud snapshots gracefully, and ensure offline writes don't trigger unhandled promise rejections.
- [ ] **Step 3: Review auth flow & error states (`firebase-auth-basics`)**
  Ensure clear, user-friendly iOS-style error alerts and proper cleanup of Firestore listeners on sign-out/unmount.
- [ ] **Step 4: Run `npm test` and type-check**
  Run: `cd sweetbake-app && npm test && ./node_modules/.bin/tsc -p . --noEmit --skipLibCheck`
  Expected: 0 errors, all tests pass.
- [ ] **Step 5: Commit**
  `git commit -m "fix: harden firestore sync, auth cleanup, and checklist expense linkage"`

---

### Task 8: Modern iOS HIG Visual & Interaction Polish (`impeccable`, `frontend-design`)

**Files:**
- Modify: `sweetbake-app/src/theme/index.ts`
- Modify: Screens & components flagged in Task 3 (`DashboardScreen.tsx`, `CalendarScreen.tsx`, `FinancialSheetScreen.tsx`, `BusinessNeedsScreen.tsx`, `DirectoryScreen.tsx`, `OrderModal.tsx`, `OrderRow.tsx`, `EmptyState.tsx`, `StatusPill.tsx`)
- Modify (as needed for parity): `SweetBake/Theme/Theme.swift` and corresponding SwiftUI views

- [ ] **Step 1: Refine design tokens (`theme/index.ts` & `Theme.swift`)**
  Standardize spacing grid, corner radii (continuous/squircle feel), subtle hairline borders, typography hierarchy, and semantic status colors while preserving the existing light pastel palette.
- [ ] **Step 2: Fix tap targets, safe areas, and keyboard/modal glitches**
  Ensure all interactive controls meet 44×44pt minimum (or have `hitSlop`), modals avoid clipping/overlap on iOS notch/home indicator, and `FlatList`s have smooth scrolling (`keyExtractor`, memoized row renders, proper bottom padding).
- [ ] **Step 3: Polish empty states, micro-copy, and haptics**
  Use consistent spring transitions and subtle haptics (`triggerHaptic`) across tab switches, filters, completions, and destructive confirmations.
- [ ] **Step 4: Commit in logical screen-sized commits**
  e.g. `polish(ui): refine iOS theme tokens and spacing`, `polish(ui): improve tap targets and modal keyboard handling`.

---

### Task 9: Resolve Any Remaining Bugs & Warnings (`systematic-debugging`)

**Files:**
- Target only files exhibiting reproducible issues found during Tasks 2–8.

- [ ] **Step 1: Reproduce each bug or glitch with clear steps**
- [ ] **Step 2: Trace root cause (never patch symptoms)**
- [ ] **Step 3: Write a regression test (if pure logic), apply minimal fix, re-run verification**
- [ ] **Step 4: Commit each fix separately**

---

### Task 10: Native iOS Project & Crash Monitoring (`xcode-project-setup`, `firebase-crashlytics`) — Optional

**Files:**
- Target: `SweetBake/` and `sweetbake-app/ios/`

- [ ] **Step 1: Only if approved in Task 4, wire Firebase Crashlytics (`firebase-crashlytics`)**
- [ ] **Step 2: If adding Swift packages or linking files, use `xcode-project-setup` to modify `.pbxproj` safely**
- [ ] **Step 3: Verify Xcode project builds cleanly (if macOS Xcode toolchain is available)**

---

### Task 11: Web Runtime, Accessibility & Performance Check (`a11y-debugging`, `chrome-devtools`, `debug-optimize-lcp`, `memory-leak-debugging`)

- [ ] **Step 1: Start Expo web preview (`npm run web`) and inspect in Chrome DevTools**
- [ ] **Step 2: Run `a11y-debugging` checks**
  Verify color contrast, labels, button roles, and focus order on key flows.
- [ ] **Step 3: Run `debug-optimize-lcp` and `memory-leak-debugging` spot checks**
  Ensure no runaway listeners/timers (`checkReminders` interval, Firestore `onSnapshot` subscriptions) leak memory across tab switches or modal open/close cycles.
- [ ] **Step 4: Fix any verified leaks or accessibility issues and re-verify**

---

### Task 12: Final Verification Gate (`verification-before-completion`)

- [ ] **Step 1: Run full TypeScript check**
  Run: `cd sweetbake-app && ./node_modules/.bin/tsc -p . --noEmit --skipLibCheck`
  Expected: exit code 0, zero errors.
- [ ] **Step 2: Run automated test suite**
  Run: `cd sweetbake-app && npm test`
  Expected: all tests pass.
- [ ] **Step 3: Review git diff & status**
  Run: `git status && git diff main --stat`
  Verify no stray debug logs, temp files, or unintended edits exist.

---

### Task 13: Code Review & Branch Integration (`requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch`)

- [ ] **Step 1: Request full-branch code review (`requesting-code-review`)**
  Inspect changes against `main` for correctness, iOS glitches, Firestore compatibility, and unused code.
- [ ] **Step 2: Evaluate & apply valid feedback (`receiving-code-review`)**
  Re-run Task 12 verification after any review fixes.
- [ ] **Step 3: Integrate branch (`finishing-a-development-branch`)**
  Choose merge to `main`, PR, or keep branch based on user preference.

---

### Task Observer Discipline (Continuous Across All Phases)

- After every 3rd completed task/step batch, record any repeatable friction, corrections, or rule gaps noticed using `task-observer` (or note why none occurred).
- Keep any proposed skill improvements staged and separate from app code changes.
