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
