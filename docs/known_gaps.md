# Known gaps (accepted, to revisit)

Updated 2026-12-18. Each item: what it is, why it is accepted, when to revisit.

- **Item form edit-mode widget tests (3, skipped).** The form loads the item after
  the first frame through a provider the test cannot drive. Behavior verified by
  hand. Revisit when the photo feature touches the form's edit mode: pass the
  loaded item into the form instead of loading it in a post-frame callback.
- **Staff-side behavior is unverified** (staff stock view, Staff pulls, Staff
  screens showing no cost) until Staff accounts exist in Phase 4.
- **Amharic and Afan Oromo text is best-effort.** Needs native-speaker review
  before real customers.
- **Local browser storage is unencrypted and not cleared at sign-out.** A shared
  browser profile would keep another user's local data. iPhone Safari may delete
  site data after about 7 days without use unless added to the Home Screen.
  Revisit in the sync-hardening phase.
- **No sync retry queue.** Failed uploads stay marked unsynced until the item is
  edited again. Revisit in the sync-hardening phase.
- **Test log noise** in stock repository tests (item repository fake). Cosmetic.

## Added 2026-12-21
- **Stock screen widget tests (3, skipped):** add-stock dialog sizing at 390 and
  1000 px, and "tapping a row opens batch history". The fake stock repository
  does not yet provide batches or the dialog controller state. Behavior verified
  by hand. Revisit when stock gets its next change (returns or write-offs).
- **Stock dialogs are private layouts**, not AppFormDialog. They have close
  controls and keep the primary button visible with the keyboard open. Migrate
  when touched next.
- **ListRowCard.subtitle is typed `dynamic`** (String or Widget). Replace with a
  proper type in the 2d cleanup.

## Added 2026-12-27
- **Auth password field freeze (mitigated).** Password and confirm-password
  fields sometimes stopped accepting input after a failed submit (mismatch or
  wrong password) on Flutter web (Chrome normal and incognito). Not caused by
  disabled/readOnly state (all fields remain enabled), not caused by password
  manager (reproduces in Incognito), no console errors. Navigating login <->
  sign-up fixed it temporarily. Root cause: AutofillGroup + autofillHints
  interaction breaks Flutter web's text input connection after a widget tree
  rebuild during error display. **Mitigation:** default is now
  `AUTH_AUTOFILL_MODE=none` (no AutofillGroup, no autofillHints). Effect:
  browsers will not offer to fill or save passwords on auth screens. Alternative
  modes for testing: `--dart-define=AUTH_AUTOFILL_MODE=email` (hints on email
  only), `hints` (hints on all fields, no group), `full` (group + hints, old
  default). Revisit with a newer Flutter stable release to test if the freeze
  is fixed upstream.

## Added 2026-12-28
- **Auth autofill stays OFF** (AUTH_AUTOFILL_MODE=none). The frozen-password-field
  bug also reproduced in a release build with full autofill, so it is not a
  debug-only effect. Revisit only when upgrading Flutter.

## Added 2026-12-29
- **Item images Storage API test requires manual test account setup.** The
  integration test at `supabase/tests/item_images_storage_api_test.dart`
  verifies RLS policies and bucket restrictions through real Storage API calls,
  but needs three manually provisioned test accounts (Owner A, Owner B, Staff A)
  with `.env.test` credentials. See `supabase/tests/README.md` for setup. This
  is safer than automated account creation with elevated privileges.
- **Item photo deletion triggers redundant signed-URL request.** Photo deletion
  succeeds and the UI updates correctly, but a stale signed-URL request for the
  deleted image still occurs immediately after removal, returning HTTP 400 /
  Object not found. This does not prevent photo removal, corrupt data, or affect
  the main workflow — it is a cosmetic network-log issue only. Accepted
  temporarily; defer further investigation until a future photo-display or
  performance improvement pass.
