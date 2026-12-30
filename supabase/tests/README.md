# Supabase Tests

This directory contains integration tests for Supabase backend features that require live API testing against a real Supabase project.

## Test Files

### `item_images_rls_test.sql`

**Status:** DEPRECATED — Does not work correctly.

This SQL-based test attempts to verify Storage RLS policies by directly manipulating `storage.objects` rows. Supabase blocks direct manipulation of storage tables via a protection trigger:

```
ERROR: 42501: Direct deletion from storage tables is not allowed. Use the Storage API instead.
```

**Do not use this test.** It is preserved for reference only. Use `item_images_storage_api_test.dart` instead.

---

### `item_images_storage_api_test.dart`

**Status:** ACTIVE

Comprehensive integration test for the `item-images` Storage bucket using the Supabase Storage API client.

#### What It Tests

**RLS Policy Enforcement:**
1. Owner A can upload to their own business/item ✓
2. Owner A cannot upload to Business B folder ✗
3. Owner A cannot upload using another business's item ID ✗
4a. Owner A can read own business images ✓
4b. Owner A cannot see Business B images ✗
5. Owner A can download own business images ✓
6. Owner A cannot download Business B images ✗
7-9. **Staff role tests DEFERRED** (Staff Management not implemented)
10. Owner A can delete own business images ✓
11. Anonymous visitor sees nothing ✗
12. **Stale JWT (NOT IMPLEMENTED)** — See test source for manual verification procedure

**Bucket Restrictions:**
13. Overwrite protection (no UPDATE policy, upsert: true) ✓
14. File size limit enforced (> 1 MB rejected) ✗
15. MIME type restriction enforced (PNG rejected) ✗
16. Valid JPEG accepted ✓
17. Valid WebP accepted ✓

**Total:** 14 automated tests (Tests 7-9 deferred until Phase 7, Test 12 not implemented)

#### Prerequisites

**IMPORTANT:** The two Owner accounts MUST belong to separate businesses (Business A and Business B) to test cross-business isolation. Do not use existing Owner accounts unless you verify they are linked to different `business_id` values.

**The test harness enforces this requirement:** After authentication, it extracts `business_id` from each user's JWT and verifies they are different. If the preflight check fails, the test exits immediately without uploading or modifying any Storage objects.

1. **Applied migration:** `supabase/migrations/20261228000000_item_images_bucket.sql`

2. **Test accounts:** Manually create two test Owner accounts in Supabase Auth:
   - **Owner A:** An owner-role user linked to Business A
   - **Owner B:** An owner-role user linked to Business B (different business)

3. **Test items:** Each business must have at least one item in the `items` table.

4. **Test configuration:** Create `.env.test` from `.env.test.example`:
   ```bash
   cp .env.test.example .env.test
   # Edit .env.test with real credentials
   ```

**Note:** Staff-related tests (Tests 7-9) are deferred until Staff Management (Phase 7) is implemented.

#### How to Create Test Accounts

```sql
-- 1. Create auth users in Supabase Dashboard → Authentication → Users → Add User
-- Use strong passwords and note the generated UUIDs

-- 2. Create businesses (run in Supabase SQL Editor)
INSERT INTO businesses (id, name, owner_user_id)
VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Test Business A', '<owner-a-uuid>'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Test Business B', '<owner-b-uuid>');

-- 3. Create profiles
INSERT INTO profiles (id, business_id, role, full_name)
VALUES
  ('<owner-a-uuid>', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'owner', 'Test Owner A'),
  ('<owner-b-uuid>', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'owner', 'Test Owner B');

-- 4. Create categories
INSERT INTO categories (id, business_id, name)
VALUES
  ('1111aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Test Category A'),
  ('1111bbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Test Category B');

-- 5. Create items
INSERT INTO items (business_id, category_id, name, unit_of_measure, master_selling_price)
VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '1111aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Test Item A', 'piece', 10.00),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '1111bbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Test Item B', 'piece', 10.00);
```

**Important:** After creating profiles, each test user must sign in once so the custom access token hook (`custom_access_token_hook`) injects their `app_role` and `business_id` claims into their JWT.

**Deferred Coverage:** Staff-related tests (Tests 7-9) will be added when Staff Management (Phase 7) is implemented. These tests verify:
- Staff can read own business images (SELECT policy)
- Staff cannot upload images (INSERT policy denial)
- Staff cannot delete images (DELETE policy denial)

**Not Implemented:** Test 12 (Stale JWT) requires manual verification - see test source for procedure.

#### Running the Test

```bash
# From project root
dart supabase/tests/item_images_storage_api_test.dart
```

The test will:
1. Authenticate as each test user
2. Fetch test item IDs from their respective businesses
3. Perform Storage API operations (upload, download, list, remove)
4. Verify RLS policies correctly allow or deny each operation
5. Verify bucket restrictions (size, MIME type, overwrite protection)
6. Clean up all test objects via Storage API
7. Exit with code 0 if all tests pass, 1 if any fail

#### Test Output

```
=== Item Images Storage API Security Test ===

Step 1: Authenticating test users...
  ✓ Signed in as ownera@example.com (business_id: aaaaaaaa-...)
  ✓ Signed in as ownerb@example.com (business_id: bbbbbbbb-...)

Step 2: Fetching test item IDs...
  ✓ Found test item: <uuid>
  ✓ Found test item: <uuid>

Step 3: Verifying separate-business requirement...
  ✓ Owner A business_id: aaaaaaaa-...
  ✓ Owner B business_id: bbbbbbbb-...
  ✓ Separate businesses confirmed

=== Running Security Tests ===

Test 1: Owner A uploads to own business and item
  ✓ PASS: Owner A can upload to own business/item

...

=== Cleanup ===

Removing 5 test object(s)...
  ✓ Removed: aaaaaaaa-.../test_1_123456.jpg
  ...

=== Test Summary ===

Total: 14 tests
Passed: 14
Failed: 0

✓ ALL TESTS PASSED AND CLEANUP COMPLETE
```

#### How It Works

**Preflight Checks:**
- After authentication, extracts `business_id` from each user's JWT
- Verifies both `business_id` values are present and valid
- Enforces that Owner A and Owner B belong to different businesses
- Exits immediately if preflight fails — no Storage operations performed
- This prevents false test passes when accounts are misconfigured

**Authentication:**
- Uses `SupabaseClient.auth.signIn()` with email/password
- Extracts `business_id` from JWT payload to verify claims
- Each test user gets an independent `SupabaseClient` instance

**RLS Enforcement:**
- All operations go through the Supabase Storage API (`storage.from('item-images')`)
- RLS policies run server-side based on JWT claims
- The test never uses `service_role` key — only `anon` key with user JWTs

**Cleanup:**
- Uses `storage.from('item-images').remove([path])` to delete test objects
- Tracks all uploaded paths in `cleanupPaths` list
- Cleanup runs even if assertions fail
- Never uses SQL `DELETE` against `storage.objects`

**Overwrite Protection:**
- Uploads a JPEG file
- Attempts to upload a different WebP file to the same path with `upsert: true`
- Verifies the upload is rejected due to missing UPDATE policy
- Downloads the original file to confirm it was not modified
- Checks that rejection is authorization-based (policy error), not just duplicate detection

**Bucket Restrictions:**
- Size limit: attempts to upload a 1,048,577 byte file (1 byte over 1 MB limit)
- MIME type: attempts to upload PNG (not in `allowed_mime_types`)
- Valid formats: uploads actual JPEG and WebP binaries with correct content types

#### Security Notes

- Test credentials are stored in `.env.test` (gitignored)
- Never commits secrets to version control
- Uses the anon key, not service_role key — same as production clients
- Test accounts are isolated test-only identities, not production users
- Cleanup is exhaustive and uses Storage API only

#### Maintenance

**When to re-run:**
- After changing Storage RLS policies
- After modifying bucket configuration (size limits, MIME types)
- After upgrading Supabase or `supabase_flutter` package
- Before deploying policy changes to production

**Updating test accounts:**
- If test business/item IDs change, no code changes needed — the test dynamically fetches them
- If test user emails/passwords change, update `.env.test` only

---

## Adding New Tests

New Supabase integration tests should follow the same pattern:

1. **Use Dart + supabase_flutter**, not SQL scripts that manipulate internal tables
2. **Store credentials in `.env.test`**, never in source files
3. **Use the anon key** with real user authentication, not service_role shortcuts
4. **Clean up all test data** via API, never direct SQL
5. **Document prerequisites and setup** in this README
6. **Exit with code 0 on pass, 1 on fail** for CI integration


---

## Deferred Test Coverage

### Staff-Related Tests (Tests 7-9)

**Status:** DEFERRED until Staff Management (Phase 7) is implemented

**Reason:** Staff Management has not been implemented yet. Creating staff accounts requires the staff management feature, which includes:
- Staff invitation/creation by Owner
- Staff role assignment
- Staff permissions enforcement
- Staff-specific UI flows

**Deferred Tests:**

1. **Test 7: Staff can read own business images**
   - **Purpose:** Verify SELECT policy allows staff to list and view images within their business
   - **Expected:** Staff A can call `storage.from('item-images').list(path: businessId)` successfully
   - **Security assertion:** Staff can only see their own business images, not other businesses

2. **Test 8: Staff cannot upload images**
   - **Purpose:** Verify INSERT policy denies staff from uploading new images
   - **Expected:** Staff A upload attempt throws policy/denied error
   - **Security assertion:** Only Owners can upload item images

3. **Test 9: Staff cannot delete images**
   - **Purpose:** Verify DELETE policy denies staff from removing images
   - **Expected:** Staff A delete attempt throws policy/denied error
   - **Security assertion:** Only Owners can delete item images

**Required Fixture:**
- Staff user account linked to Business A with `role='staff'` in profiles table
- Environment variables: `TEST_STAFF_A_EMAIL`, `TEST_STAFF_A_PASSWORD`

**When to Restore:**
Once Staff Management (Phase 7) is complete:
1. Uncomment Tests 7-9 in `item_images_storage_api_test.dart`
2. Add staff credentials to `.env.test.example`
3. Update README prerequisites to include Staff A account creation
4. Update test count from 14 to 17 automated tests

---

## Current Test Status Summary

**Automated Tests:** 14
- Tests 1-6: Owner upload/download and cross-business isolation ✓
- Test 10: Owner deletion ✓
- Test 11: Anonymous access denial ✓
- Tests 13-17: Overwrite protection and bucket restrictions ✓

**Not Implemented:** 1
- Test 12: Stale JWT (requires manual verification)

**Deferred:** 3
- Tests 7-9: Staff role tests (require Staff Management Phase 7)
