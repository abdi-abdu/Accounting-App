// Integration test for item-images bucket Storage API security.
// Item Images Storage Security Test
//
// This test verifies RLS policies, bucket restrictions, and overwrite protection
// through REAL Storage API requests against a live Supabase project.
//
// SETUP REQUIREMENTS:
//
// 1. Create a `.env.test` file in the **project root** (not in supabase/tests/) with:
//    SUPABASE_URL=https://your-project.supabase.co
//    SUPABASE_ANON_KEY=your-anon-key
//    TEST_OWNER_A_EMAIL=ownera@example.com
//    TEST_OWNER_A_PASSWORD=password123
//    TEST_OWNER_B_EMAIL=ownerb@example.com
//    TEST_OWNER_B_PASSWORD=password456
//
//    Note: Staff-related credentials removed. Tests 7-9 are deferred until Staff Management is implemented.
//
//    Copy from: cp .env.test.example .env.test
//
// 2. Manually create two test Owner accounts in Supabase Auth:
//    - Owner A: linked to Business A via profiles table
//    - Owner B: linked to Business B via profiles table
//
// 3. Create at least one test item in each business's items table.
//
// 4. Applied migrations (both already executed):
//    - supabase/migrations/20261228000000_item_images_bucket.sql (original bucket/policies)
//    - supabase/migrations/20261229000000_fix_item_images_insert_policy.sql (corrective INSERT policy fix)
//    DO NOT reapply either migration.
//
// RUN COMMAND:
//   dart supabase/tests/item_images_storage_api_test.dart
//
// The test authenticates as each user, performs Storage API operations, and
// verifies that RLS policies correctly allow or deny access. All test objects
// are cleaned up at the end (even if assertions fail).

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:supabase/supabase.dart';

// Test image fixtures: 1x1 pixel images in different formats
final Uint8List _jpeg1x1 = Uint8List.fromList([
  0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
  0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
  0x00, 0x08, 0x06, 0x06, 0x07, 0x06, 0x05, 0x08, 0x07, 0x07, 0x07, 0x09,
  0x09, 0x08, 0x0A, 0x0C, 0x14, 0x0D, 0x0C, 0x0B, 0x0B, 0x0C, 0x19, 0x12,
  0x13, 0x0F, 0x14, 0x1D, 0x1A, 0x1F, 0x1E, 0x1D, 0x1A, 0x1C, 0x1C, 0x20,
  0x24, 0x2E, 0x27, 0x20, 0x22, 0x2C, 0x23, 0x1C, 0x1C, 0x28, 0x37, 0x29,
  0x2C, 0x30, 0x31, 0x34, 0x34, 0x34, 0x1F, 0x27, 0x39, 0x3D, 0x38, 0x32,
  0x3C, 0x2E, 0x33, 0x34, 0x32, 0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01,
  0x00, 0x01, 0x01, 0x01, 0x11, 0x00, 0xFF, 0xC4, 0x00, 0x14, 0x00, 0x01,
  0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, 0x03, 0xFF, 0xC4, 0x00, 0x14, 0x10, 0x01, 0x00, 0x00,
  0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00,
  0x37, 0xFF, 0xD9,
]); // 164 bytes

final Uint8List _webp1x1 = Uint8List.fromList([
  0x52, 0x49, 0x46, 0x46, 0x1A, 0x00, 0x00, 0x00, 0x57, 0x45, 0x42, 0x50,
  0x56, 0x50, 0x38, 0x20, 0x0E, 0x00, 0x00, 0x00, 0x30, 0x01, 0x00, 0x9D,
  0x01, 0x2A, 0x01, 0x00, 0x01, 0x00, 0x00, 0x62, 0x00, 0x00,
]); // 38 bytes

final Uint8List _png1x1 = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]); // 67 bytes (PNG not in allowed types, for negative testing)

// Large file for size testing (> 1MB limit)
Uint8List _largeFile() {
  return Uint8List(1048577); // 1 byte over 1MB limit
}

class TestUser {
  final String email;
  final String password;
  String? businessId;
  String? itemId;
  late SupabaseClient client;

  TestUser(this.email, this.password);

  Future<void> signIn(String url, String anonKey) async {
    client = SupabaseClient(url, anonKey);
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.session == null) {
      throw Exception('Sign-in failed for $email');
    }

    // Extract business_id from JWT
    final token = response.session!.accessToken;
    final parts = token.split('.');
    if (parts.length != 3) throw Exception('Invalid JWT structure');

    // Decode payload (base64url)
    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    final json = jsonDecode(decoded) as Map<String, dynamic>;

    businessId = json['business_id'] as String?;
    print('  ✓ Signed in as $email (business_id: $businessId)');
  }

  Future<void> fetchTestItemId() async {
    if (businessId == null) {
      throw Exception('Cannot fetch item without business_id');
    }

    final response = await client
        .from('items')
        .select('id')
        .eq('business_id', businessId!)
        .limit(1)
        .maybeSingle();

    if (response == null) {
      throw Exception('No test item found for business $businessId');
    }

    itemId = response['id'] as String;
    print('  ✓ Found test item: $itemId');
  }

  String objectPath(String filename) {
    if (businessId == null || itemId == null) {
      throw Exception('Cannot build path without business_id and item_id');
    }
    return '$businessId/$itemId/$filename';
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }
}

void main() async {
  print('\n=== Item Images Storage API Security Test ===\n');

  // Load environment
  final envFile = File('.env.test');
  if (!envFile.existsSync()) {
    print('❌ SETUP ERROR: .env.test not found.');
    print('   Create .env.test with test credentials (see file header).\n');
    exit(1);
  }

  final env = <String, String>{};
  for (final line in await envFile.readAsLines()) {
    if (line.trim().isEmpty || line.startsWith('#')) continue;
    final parts = line.split('=');
    if (parts.length == 2) {
      env[parts[0].trim()] = parts[1].trim();
    }
  }

  final url = env['SUPABASE_URL'];
  final anonKey = env['SUPABASE_ANON_KEY'];
  final ownerAEmail = env['TEST_OWNER_A_EMAIL'];
  final ownerAPass = env['TEST_OWNER_A_PASSWORD'];
  final ownerBEmail = env['TEST_OWNER_B_EMAIL'];
  final ownerBPass = env['TEST_OWNER_B_PASSWORD'];

  if (url == null || anonKey == null) {
    print('❌ SETUP ERROR: SUPABASE_URL or SUPABASE_ANON_KEY missing.\n');
    exit(1);
  }

  if (ownerAEmail == null || ownerAPass == null ||
      ownerBEmail == null || ownerBPass == null) {
    print('❌ SETUP ERROR: Test user credentials missing in .env.test.\n');
    exit(1);
  }

  // Initialize test users
  final ownerA = TestUser(ownerAEmail, ownerAPass);
  final ownerB = TestUser(ownerBEmail, ownerBPass);

  print('Step 1: Authenticating test users...');
  try {
    await ownerA.signIn(url, anonKey);
    await ownerB.signIn(url, anonKey);
  } catch (e) {
    print('❌ SETUP ERROR: Authentication failed: $e\n');
    exit(1);
  }

  print('\nStep 2: Fetching test item IDs...');
  try {
    await ownerA.fetchTestItemId();
    await ownerB.fetchTestItemId();
  } catch (e) {
    print('❌ SETUP ERROR: Could not find test items: $e\n');
    exit(1);
  }

  // PREFLIGHT: Enforce separate-business requirement
  print('\nStep 3: Verifying separate-business requirement...');

  if (ownerA.businessId == null || ownerB.businessId == null) {
    print('❌ PREFLIGHT FAILED: business_id missing from JWT claims.\n');
    print('Owner A business_id: ${ownerA.businessId ?? "NULL"}');
    print('Owner B business_id: ${ownerB.businessId ?? "NULL"}\n');
    print('Ensure both test accounts have profiles with valid business_id values.');
    print('Each user must sign in at least once so the custom_access_token_hook');
    print('injects app_role and business_id into their JWT.\n');
    exit(1);
  }

  if (ownerA.businessId == ownerB.businessId) {
    print('❌ PREFLIGHT FAILED: Owner A and Owner B belong to the SAME business.\n');
    print('Owner A business_id: ${ownerA.businessId}');
    print('Owner B business_id: ${ownerB.businessId}\n');
    print('Cross-business isolation tests require two Owner accounts from DIFFERENT businesses.');
    print('See supabase/tests/README.md for account setup instructions.\n');
    exit(1);
  }

  print('  ✓ Owner A business_id: ${ownerA.businessId}');
  print('  ✓ Owner B business_id: ${ownerB.businessId}');
  print('  ✓ Separate businesses confirmed\n');

  // Test results tracking
  final results = <String, bool>{};
  final cleanupPaths = <String>[];
  final cleanupFailures = <String>[];

  void recordPass(String test) {
    results[test] = true;
    print('  ✓ PASS: $test');
  }

  void recordFail(String test, String reason) {
    results[test] = false;
    print('  ✗ FAIL: $test - $reason');
  }

  print('=== Running Security Tests ===\n');

  // TEST 1: Owner A uploads to own business/item
  print('Test 1: Owner A uploads to own business and item');
  try {
    final path = ownerA.objectPath('test_1_${DateTime.now().millisecondsSinceEpoch}.jpg');
    cleanupPaths.add(path);
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    recordPass('Owner A can upload to own business/item');
  } catch (e) {
    recordFail('Owner A can upload to own business/item', e.toString());
  }

  // TEST 2: Owner A uploads to Business B folder
  print('\nTest 2: Owner A uploads to Business B folder (should deny)');
  try {
    final path = '${ownerB.businessId}/${ownerB.itemId}/test_2_deny_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    // If upload unexpectedly succeeds, register for cleanup
    cleanupPaths.add(path);
    recordFail('Owner A denied for Business B folder', 'Upload succeeded (should have failed)');
  } catch (e) {
    if (e.toString().contains('policy') || e.toString().contains('denied') ||
        e.toString().contains('not allowed') || e.toString().contains('new row violates')) {
      recordPass('Owner A denied for Business B folder');
    } else {
      recordFail('Owner A denied for Business B folder', 'Unexpected error: $e');
    }
  }

  // TEST 3: Owner A uploads using Business A folder but Business B item
  print('\nTest 3: Owner A uploads with Business B item ID (should deny)');
  try {
    final path = '${ownerA.businessId}/${ownerB.itemId}/test_3_deny_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    // If upload unexpectedly succeeds, register for cleanup
    cleanupPaths.add(path);
    recordFail('Owner A denied for other business item', 'Upload succeeded (should have failed)');
  } catch (e) {
    if (e.toString().contains('policy') || e.toString().contains('denied') ||
        e.toString().contains('not allowed') || e.toString().contains('new row violates')) {
      recordPass('Owner A denied for other business item');
    } else {
      recordFail('Owner A denied for other business item', 'Unexpected error: $e');
    }
  }

  // TEST 4a: Owner A reads own business images
  print('\nTest 4a: Owner A reads own business images');
  try {
    final files = await ownerA.client.storage
        .from('item-images')
        .list(path: ownerA.businessId);
    if (files.isNotEmpty) {
      recordPass('Owner A can read own business images');
    } else {
      recordFail('Owner A can read own business images', 'No files visible');
    }
  } catch (e) {
    recordFail('Owner A can read own business images', e.toString());
  }

  // TEST 4b: Owner A reads Business B images
  print('\nTest 4b: Owner A reads Business B images (should deny/empty)');
  try {
    final files = await ownerA.client.storage
        .from('item-images')
        .list(path: ownerB.businessId);
    if (files.isEmpty) {
      recordPass('Owner A cannot see Business B images');
    } else {
      recordFail('Owner A cannot see Business B images', 'Found ${files.length} file(s)');
    }
  } catch (e) {
    // Access denied is also acceptable
    if (e.toString().contains('policy') || e.toString().contains('denied')) {
      recordPass('Owner A cannot see Business B images');
    } else {
      recordFail('Owner A cannot see Business B images', e.toString());
    }
  }

  // TEST 5: Owner A downloads own image
  print('\nTest 5: Owner A downloads own business image');
  try {
    final testPath = ownerA.objectPath('test_5_download_${DateTime.now().millisecondsSinceEpoch}.jpg');
    cleanupPaths.add(testPath);

    // Upload first
    await ownerA.client.storage.from('item-images').uploadBinary(
      testPath,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );

    // Then download
    final bytes = await ownerA.client.storage.from('item-images').download(testPath);
    if (bytes.isNotEmpty) {
      recordPass('Owner A can download own business image');
    } else {
      recordFail('Owner A can download own business image', 'Downloaded empty file');
    }
  } catch (e) {
    recordFail('Owner A can download own business image', e.toString());
  }

  // TEST 6: Owner A downloads Business B image (needs setup)
  print('\nTest 6: Owner A downloads Business B image (should deny)');
  String? pathB;
  try {
    // First, have Owner B upload a file
    pathB = ownerB.objectPath('test_6_ownerb_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ownerB.client.storage.from('item-images').uploadBinary(
      pathB,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );

    // Owner A tries to download it
    await ownerA.client.storage.from('item-images').download(pathB);
    recordFail('Owner A denied download of Business B image', 'Download succeeded (should have failed)');
  } catch (e) {
    if (e.toString().contains('policy') || e.toString().contains('denied') ||
        e.toString().contains('not found') || e.toString().contains('Object not found')) {
      recordPass('Owner A denied download of Business B image');
    } else {
      recordFail('Owner A denied download of Business B image', 'Unexpected error: $e');
    }
  } finally {
    // Always cleanup Business B object using Owner B's authenticated client
    if (pathB != null) {
      try {
        await ownerB.client.storage.from('item-images').remove([pathB]);
      } catch (cleanupError) {
        print('  Warning: Failed to cleanup Business B test object: $cleanupError');
        cleanupFailures.add(pathB);
      }
    }
  }

  // TESTS 7-9: DEFERRED — Staff Management not yet implemented
  // These tests will be enabled once Staff Management (Phase 7) is complete.
  //
  // Test 7: Staff can read own business images (SELECT policy verification)
  // Test 8: Staff cannot upload images (INSERT policy verification)
  // Test 9: Staff cannot delete images (DELETE policy verification)
  //
  // Required fixture: Staff user linked to Business A with role='staff'
  print('\nTests 7-9: Staff role tests DEFERRED (Staff Management not implemented)');

  // TEST 10: Owner A deletes own business image
  print('\nTest 10: Owner A deletes own business image');
  try {
    final path = ownerA.objectPath('test_10_delete_${DateTime.now().millisecondsSinceEpoch}.jpg');

    // Upload first
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );

    // Then delete
    await ownerA.client.storage.from('item-images').remove([path]);
    recordPass('Owner A can delete own business image');

    // Remove from cleanup list since it's already deleted
    cleanupPaths.remove(path);
  } catch (e) {
    recordFail('Owner A can delete own business image', e.toString());
  }

  // TEST 11: Anonymous visitor denied access to known object
  print('\nTest 11: Anonymous visitor denied access to known object');
  String? test11Path;
  bool test11FixtureOk = false;
  try {
    // Step 1: Owner A uploads a known test image
    test11Path = ownerA.objectPath('test_11_anon_check_${DateTime.now().millisecondsSinceEpoch}.jpg');
    cleanupPaths.add(test11Path);

    await ownerA.client.storage.from('item-images').uploadBinary(
      test11Path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );

    // Step 2: Owner A verifies the object exists and is downloadable
    try {
      final ownerDownload = await ownerA.client.storage.from('item-images').download(test11Path);
      if (ownerDownload.isEmpty) {
        recordFail('Anonymous visitor denied access',
            'FIXTURE FAILURE: Owner A cannot download uploaded object (empty response)');
      } else {
        test11FixtureOk = true;
      }
    } catch (e) {
      recordFail('Anonymous visitor denied access',
          'FIXTURE FAILURE: Owner A cannot download uploaded object: $e');
    }

    // Step 3: Anonymous client attempts to download the same verified object
    // Only run if fixture setup succeeded
    if (test11FixtureOk) {
      final anonClient = SupabaseClient(url, anonKey);
      try {
        await anonClient.storage.from('item-images').download(test11Path);
        recordFail('Anonymous visitor denied access',
            'Anonymous download succeeded (should have been denied)');
      } on StorageException catch (e) {
        // StorageException provides structured error information
        final statusCode = e.statusCode;
        final errorCode = e.error;
        final message = e.message;

        // Try to parse nested JSON error body from message
        // SDK may return outer 400 with nested Storage error in message
        String? innerStatusCode;
        String? innerError;
        String? innerCode;
        if (message.trim().startsWith('{') && message.trim().endsWith('}')) {
          try {
            final parsed = jsonDecode(message);
            if (parsed is Map<String, dynamic>) {
              innerStatusCode = parsed['statusCode']?.toString();
              innerError = parsed['error']?.toString();
              innerCode = parsed['code']?.toString();
            }
          } catch (_) {
            // JSON parse failed, continue with outer fields
          }
        }

        // Accept explicit Storage not-found denial (RLS hiding object)
        if ((innerStatusCode == '404' && innerError == 'not_found') ||
            innerCode == 'NoSuchKey') {
          recordPass('Anonymous visitor denied access');
        // Accept explicit authorization denial
        } else if (statusCode == '403' || errorCode == 'policy_violation') {
          recordPass('Anonymous visitor denied access');
        } else {
          recordFail('Anonymous visitor denied access',
              'INCONCLUSIVE: Cannot reliably classify error. '
              'SDK: status=$statusCode, error=$errorCode, message=$message');
        }
      } catch (e) {
        // Non-StorageException - cannot reliably classify
        recordFail('Anonymous visitor denied access',
            'INCONCLUSIVE: Non-StorageException type ${e.runtimeType}. Details: $e');
      }
    }
  } catch (e) {
    recordFail('Anonymous visitor denied access', 'Unexpected outer exception: $e');
  }

  // TEST 12: Stale JWT (authenticated user without business_id claim)
  //
  // **NOT IMPLEMENTED** — This test cannot be safely automated.
  //
  // SCENARIO: A user who has signed up and confirmed email but not completed
  // business setup would have a valid Supabase JWT where custom_access_token_hook
  // returns NULL for business_id because no profiles row exists yet.
  //
  // WHY NOT AUTOMATED:
  // 1. Creating such a user requires auth.users row without profiles row
  // 2. Deleting profiles after sign-in breaks foreign key constraints (stock_batches, sales)
  // 3. Cannot safely forge JWTs with missing claims without exposing signing secrets
  // 4. The app already mitigates: router redirects incomplete accounts to business setup
  //
  // MANUAL VERIFICATION:
  // 1. Create test auth user in Supabase Dashboard
  // 2. Do NOT create profiles row
  // 3. Sign in via Supabase Auth API
  // 4. Use returned JWT to attempt Storage operations
  // 5. Verify: All operations denied (business_id = NULL fails RLS policy)
  //
  print('\nTest 12: Stale JWT - NOT IMPLEMENTED (see test source for manual procedure)');
  print('  ⚠ SKIP: Requires manual verification with controlled test account');

  // TEST 13: Overwrite protection (no UPDATE policy)
  print('\nTest 13: Overwrite protection (upsert: true with no UPDATE policy)');
  try {
    final path = ownerA.objectPath('test_13_overwrite_${DateTime.now().millisecondsSinceEpoch}.jpg');
    cleanupPaths.add(path);

    // Upload original JPEG and store complete byte array
    final originalBytes = Uint8List.fromList(_jpeg1x1);
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      originalBytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );

    // Attempt to overwrite with different content using upsert: true
    // This should be rejected because there is no UPDATE policy
    try {
      await ownerA.client.storage.from('item-images').uploadBinary(
        path,
        _webp1x1,
        fileOptions: const FileOptions(
          contentType: 'image/webp',
          upsert: true,  // ✓ This tests UPDATE policy absence
        ),
      );
      // If we get here, overwrite succeeded (should not happen)
      recordFail('Overwrite protection (no UPDATE policy)',
          'Overwrite succeeded (should have failed)');
    } on StorageException catch (e) {
      // StorageException provides structured error information
      // Expected: policy violation (403) or similar authorization denial
      final statusCode = e.statusCode;
      final errorCode = e.error;

      // Download and perform complete byte comparison
      final downloaded = await ownerA.client.storage.from('item-images').download(path);

      // Compare every byte
      bool bytesMatch = true;
      if (downloaded.length != originalBytes.length) {
        bytesMatch = false;
      } else {
        for (int i = 0; i < originalBytes.length; i++) {
          if (downloaded[i] != originalBytes[i]) {
            bytesMatch = false;
            break;
          }
        }
      }

      if (!bytesMatch) {
        recordFail('Overwrite protection (no UPDATE policy)',
            'File was modified despite rejection. Downloaded ${downloaded.length} bytes, '
            'expected ${originalBytes.length} bytes. Error: status=$statusCode, code=$errorCode, msg=${e.message}');
      } else if (statusCode == '403' || errorCode == 'policy_violation') {
        // 403 Forbidden or explicit policy_violation is reliable authorization denial
        // 401 is ambiguous (could be expired session, not UPDATE policy absence)
        recordPass('Overwrite protection (no UPDATE policy)');
      } else {
        // Rejection occurred and bytes match, but status/code not clearly authorization
        recordFail('Overwrite protection (no UPDATE policy)',
            'INCONCLUSIVE: Overwrite rejected and original preserved, but error status/code '
            'does not reliably confirm authorization denial (401 is ambiguous). Status: $statusCode, Code: $errorCode, Message: ${e.message}');
      }
    } catch (e) {
      // Non-StorageException - cannot determine structure
      final downloaded = await ownerA.client.storage.from('item-images').download(path);

      bool bytesMatch = true;
      if (downloaded.length != originalBytes.length) {
        bytesMatch = false;
      } else {
        for (int i = 0; i < originalBytes.length; i++) {
          if (downloaded[i] != originalBytes[i]) {
            bytesMatch = false;
            break;
          }
        }
      }

      if (!bytesMatch) {
        recordFail('Overwrite protection (no UPDATE policy)',
            'File was modified despite rejection. Error type: ${e.runtimeType}, Details: $e');
      } else {
        recordFail('Overwrite protection (no UPDATE policy)',
            'INCONCLUSIVE: Overwrite rejected and original preserved, but exception type '
            '${e.runtimeType} does not expose structured error info. Details: $e');
      }
    }
  } catch (e) {
    recordFail('Overwrite protection (no UPDATE policy)', 'Unexpected outer exception: $e');
  }

  // TEST 14: File size limit (1 MB)
  print('\nTest 14: File size limit (> 1 MB rejected)');
  try {
    final path = ownerA.objectPath('test_14_large_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _largeFile(),
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    // If upload unexpectedly succeeds, register for cleanup
    cleanupPaths.add(path);
    recordFail('File size limit enforced', 'Large file upload succeeded (should have failed)');
  } on StorageException catch (e) {
    // Must be bucket-level validation error, not RLS denial
    final statusCode = e.statusCode;
    final errorCode = e.error;
    final message = e.message;

    // RLS denials are 403/policy_violation - must fail
    if (statusCode == '403' || errorCode == 'policy_violation' ||
        message.contains('policy') || message.contains('row-level security')) {
      recordFail('File size limit enforced',
          'RLS denial (403/policy_violation), not bucket size validation. Status: $statusCode, Error: $errorCode, Message: $message');
    // Supabase bucket size limit returns 413 Payload Too Large
    } else if (statusCode == '413' || errorCode == 'Payload too large') {
      recordPass('File size limit enforced');
    } else {
      recordFail('File size limit enforced',
          'Unexpected error. Status: $statusCode, Error: $errorCode, Message: $message');
    }
  } catch (e) {
    recordFail('File size limit enforced', 'Non-StorageException error: $e');
  }

  // TEST 15: MIME type restriction (PNG not allowed)
  print('\nTest 15: MIME type restriction (PNG rejected)');
  try {
    final path = ownerA.objectPath('test_15_png_${DateTime.now().millisecondsSinceEpoch}.png');
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _png1x1,
      fileOptions: const FileOptions(contentType: 'image/png'),
    );
    // If upload unexpectedly succeeds, register for cleanup
    cleanupPaths.add(path);
    recordFail('MIME type restriction enforced', 'PNG upload succeeded (should have failed)');
  } on StorageException catch (e) {
    // Must be bucket-level validation error, not RLS denial
    final statusCode = e.statusCode;
    final errorCode = e.error;
    final message = e.message;

    // RLS denials are 403/policy_violation - must fail
    if (statusCode == '403' || errorCode == 'policy_violation' ||
        message.contains('policy') || message.contains('row-level security')) {
      recordFail('MIME type restriction enforced',
          'RLS denial (403/policy_violation), not bucket MIME validation. Status: $statusCode, Error: $errorCode, Message: $message');
    // Supabase bucket MIME type restriction returns 422 or specific error code
    } else if (statusCode == '422' || errorCode == 'invalid_mime_type' ||
        message.contains('mime type') || message.contains('not allowed')) {
      recordPass('MIME type restriction enforced');
    } else {
      recordFail('MIME type restriction enforced',
          'Unexpected error. Status: $statusCode, Error: $errorCode, Message: $message');
    }
  } catch (e) {
    recordFail('MIME type restriction enforced', 'Non-StorageException error: $e');
  }

  // TEST 16: Valid JPEG accepted
  print('\nTest 16: Valid JPEG accepted');
  try {
    final path = ownerA.objectPath('test_16_jpeg_${DateTime.now().millisecondsSinceEpoch}.jpg');
    cleanupPaths.add(path);
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _jpeg1x1,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    recordPass('Valid JPEG accepted');
  } catch (e) {
    recordFail('Valid JPEG accepted', e.toString());
  }

  // TEST 17: Valid WebP accepted
  print('\nTest 17: Valid WebP accepted');
  try {
    final path = ownerA.objectPath('test_17_webp_${DateTime.now().millisecondsSinceEpoch}.webp');
    cleanupPaths.add(path);
    await ownerA.client.storage.from('item-images').uploadBinary(
      path,
      _webp1x1,
      fileOptions: const FileOptions(contentType: 'image/webp'),
    );
    recordPass('Valid WebP accepted');
  } catch (e) {
    recordFail('Valid WebP accepted', e.toString());
  }

  // CLEANUP
  print('\n=== Cleanup ===\n');
  print('Removing ${cleanupPaths.length} test object(s)...');

  for (final path in cleanupPaths) {
    try {
      await ownerA.client.storage.from('item-images').remove([path]);
      print('  ✓ Removed: $path');
    } catch (e) {
      print('  ✗ Failed to remove $path: $e');
      cleanupFailures.add(path);
    }
  }

  // Sign out
  await ownerA.signOut();
  await ownerB.signOut();

  // SUMMARY
  print('\n=== Test Summary ===\n');

  final passed = results.values.where((v) => v).length;
  final failed = results.values.where((v) => !v).length;
  final total = results.length;

  print('Total: $total tests');
  print('Passed: $passed');
  print('Failed: $failed');

  if (failed > 0) {
    print('\nFailed tests:');
    results.forEach((test, result) {
      if (!result) {
        print('  ✗ $test');
      }
    });
  }

  if (cleanupFailures.isNotEmpty) {
    print('\n⚠ Cleanup incomplete:');
    for (final path in cleanupFailures) {
      print('  ✗ $path');
    }
    print('\nWARNING: ${cleanupFailures.length} test object(s) remain in Storage.');
    print('Manual cleanup required to prevent test pollution.');
  }

  final allPassed = failed == 0;
  final cleanupOk = cleanupFailures.isEmpty;

  if (allPassed && cleanupOk) {
    print('\n✓ ALL TESTS PASSED AND CLEANUP COMPLETE\n');
  } else if (allPassed && !cleanupOk) {
    print('\n⚠ TESTS PASSED BUT CLEANUP INCOMPLETE\n');
  } else {
    print('\n✗ SOME TESTS FAILED\n');
  }

  // Exit with failure if tests failed OR cleanup incomplete
  exit((failed == 0 && cleanupFailures.isEmpty) ? 0 : 1);
}
