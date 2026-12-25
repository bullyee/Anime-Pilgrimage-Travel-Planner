import urllib.request
import urllib.error
import datetime
import json
import base64
import sys
import time

def create_jwt(user_id, email=None, sign_in_provider=None):
    header = base64.urlsafe_b64encode(b'{"alg":"none","typ":"JWT"}').decode('utf-8').rstrip('=')
    email_field = f',"email":"{email}"' if email else ''
    provider_field = f',"firebase":{{"sign_in_provider":"{sign_in_provider}"}}' if sign_in_provider else ''
    payload = base64.urlsafe_b64encode(
        f'{{"sub":"{user_id}","user_id":"{user_id}","aud":"trip-planner-2775c","iss":"https://securetoken.google.com/trip-planner-2775c"{email_field}{provider_field}}}'.encode('utf-8')
    ).decode('utf-8').rstrip('=')
    return f"{header}.{payload}."

BASE_URL = 'http://127.0.0.1:8080/v1/projects/trip-planner-2775c/databases/(default)/documents'

def api_request(method, path, data=None, user_id=None, email=None, sign_in_provider=None, admin=False):
    url = f"{BASE_URL}{path}" if path.startswith(':') else f"{BASE_URL}/{path}"
    headers = {'Content-Type': 'application/json'}
    if admin:
        headers['Authorization'] = "Bearer owner"
    elif user_id:
        headers['Authorization'] = f"Bearer {create_jwt(user_id, email=email, sign_in_provider=sign_in_provider)}"
    
    body = json.dumps(data).encode('utf-8') if data else None
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, json.loads(resp.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode('utf-8')

def main():
    print("=== RUNNING FIRESTORE RULES V2 & STAGE 4 RBAC TEST SUITE ===")
    tests_passed = 0
    tests_total = 0

    def assert_status(desc, expected_code, actual_code, resp=None):
        nonlocal tests_passed, tests_total
        tests_total += 1
        if actual_code == expected_code:
            print(f" [PASS] {desc}")
            tests_passed += 1
        else:
            print(f" [FAIL] {desc}: expected {expected_code}, got {actual_code}")
            if resp:
                print(f"   Response: {resp}")
            sys.exit(1)

    # 1. Legacy trips writes are denied (read-only mode in schema v13)
    legacy_trip_data = {
        'fields': {
            'id': {'stringValue': 'legacy_trip_1'},
            'authorId': {'stringValue': 'alice'},
            'members': {'arrayValue': {'values': [{'stringValue': 'alice'}]}},
        }
    }
    code, _ = api_request('POST', 'trips?documentId=legacy_trip_1', legacy_trip_data, user_id='alice')
    assert_status("Legacy trips: Create is denied in v13 (403)", 403, code)

    code, _ = api_request('PATCH', 'trips/legacy_trip_1', legacy_trip_data, user_id='alice')
    assert_status("Legacy trips: Update is denied in v13 (403)", 403, code)

    code, _ = api_request('DELETE', 'trips/legacy_trip_1', user_id='alice')
    assert_status("Legacy trips: Delete is denied in v13 (403)", 403, code)

    time_chunk_data = {'fields': {'id': {'stringValue': 'chunk_1'}}}
    code, _ = api_request('POST', 'trips/legacy_trip_1/timeChunks?documentId=chunk_1', time_chunk_data, user_id='alice')
    assert_status("Legacy timeChunks: Create is denied in v13 (403)", 403, code)

    poi_data = {'fields': {'id': {'stringValue': 'poi_1'}}}
    code, _ = api_request('POST', 'trips/legacy_trip_1/pois?documentId=poi_1', poi_data, user_id='alice')
    assert_status("Legacy pois: Create is denied in v13 (403)", 403, code)

    # 2. tripsV2: Unauthenticated create must be denied
    v2_trip_data = {
        'fields': {
            'id': {'stringValue': 'trip_v2_1'},
            'title': {'stringValue': 'Kyoto Trip'},
            'ownerId': {'stringValue': 'alice'},
            'sharing': {'stringValue': 'group'},
            'members': {'arrayValue': {'values': [{'stringValue': 'alice'}]}},
            'dayCount': {'integerValue': '3'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2?documentId=trip_v2_1', v2_trip_data, user_id=None)
    assert_status("tripsV2: Unauthenticated create denied (403)", 403, code)

    # 3. tripsV2: Owner create with owner listed in members succeeds
    code, _ = api_request('POST', 'tripsV2?documentId=trip_v2_1', v2_trip_data, user_id='alice')
    assert_status("tripsV2: Authenticated owner create succeeds (200)", 200, code)

    # 4. tripsV2: Non-member reading trip denied
    code, _ = api_request('GET', 'tripsV2/trip_v2_1', user_id='intruder_bob')
    assert_status("tripsV2: Non-member read denied (403)", 403, code)

    # 5. tripsV2: Member reading trip succeeds
    code, _ = api_request('GET', 'tripsV2/trip_v2_1', user_id='alice')
    assert_status("tripsV2: Member read succeeds (200)", 200, code)

    # 6. tripsV2: Direct hard delete denied
    code, _ = api_request('DELETE', 'tripsV2/trip_v2_1', user_id='alice')
    assert_status("tripsV2: Direct delete denied (403)", 403, code)

    # 7. tripsV2: Member creating day block succeeds
    day_data = {
        'fields': {
            'id': {'stringValue': 'day_1'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'sortKey': {'stringValue': 'a0'},
            'title': {'stringValue': 'Day 1 Arashiyama'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/days?documentId=day_1', day_data, user_id='alice')
    assert_status("tripsV2/days: Member create day block succeeds (200)", 200, code)

    # 8. tripsV2: Non-member creating day block denied
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/days?documentId=day_2', day_data, user_id='intruder_bob')
    assert_status("tripsV2/days: Non-member create day block denied (403)", 403, code)

    # 9. tripsV2: Member creating stop succeeds
    stop_data = {
        'fields': {
            'id': {'stringValue': 'stop_1'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Toyosato School'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_1', stop_data, user_id='alice')
    assert_status("tripsV2/stops: Member create stop succeeds (200)", 200, code)

    # 9b. tripsV2: Member creating stop with valid note (<= 2000 chars) succeeds (200)
    stop_with_note = {
        'fields': {
            'id': {'stringValue': 'stop_note_valid'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Toyosato School with Note'},
            'note': {'stringValue': 'Meet at 09:00 AM at the gate'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_note_valid', stop_with_note, user_id='alice')
    assert_status("tripsV2/stops: Stop with valid note succeeds (200)", 200, code)

    # 9c. tripsV2: Stop with oversized note (> 2000 chars) denied (403)
    stop_oversized_note = {
        'fields': {
            'id': {'stringValue': 'stop_note_invalid'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Oversized Note Stop'},
            'note': {'stringValue': 'x' * 2001},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_note_invalid', stop_oversized_note, user_id='alice')
    assert_status("tripsV2/stops: Stop with oversized note > 2000 chars denied (403)", 403, code)

    # 9d. tripsV2: Stop with frame positions and a merge target succeeds (200)
    stop_with_shots = {
        'fields': {
            'id': {'stringValue': 'stop_shots_valid'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Uji Bridge'},
            'frameShots': {'mapValue': {'fields': {
                'frame_1': {'mapValue': {'fields': {
                    'lat': {'doubleValue': 34.8921},
                    'lng': {'doubleValue': 135.8075},
                    'note': {'stringValue': 'Third bay'},
                }}},
            }}},
            'mergedInto': {'stringValue': 'stop_1'},
            'deletedAt': {'timestampValue': '2026-11-27T00:00:00Z'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_shots_valid', stop_with_shots, user_id='alice')
    assert_status("tripsV2/stops: Merged stop's tombstone with frameShots and mergedInto succeeds (200)", 200, code)

    # 9e. tripsV2: a merged stop's tombstone with its TTL (expireAt ~30 days ahead) succeeds (200)
    expire_at = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(days=30)).strftime('%Y-%m-%dT%H:%M:%SZ')
    merged_with_ttl = {
        'fields': {
            'id': {'stringValue': 'stop_merged_ttl'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Uji Bridge (merged)'},
            'mergedInto': {'stringValue': 'stop_1'},
            'deletedAt': {'timestampValue': '2026-11-27T00:00:00Z'},
            'expireAt': {'timestampValue': expire_at},
            'addedBy': {'stringValue': 'alice'},
            'updatedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_merged_ttl', merged_with_ttl, user_id='alice')
    assert_status("tripsV2/stops: Merged stop's tombstone with expireAt succeeds (200)", 200, code)

    # 9f. tripsV2: a live stop with mergedInto null succeeds (200), as after a restore
    restored = {
        'fields': {
            'id': {'stringValue': 'stop_restored'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Restored Stop'},
            'mergedInto': {'nullValue': None},
            'deletedAt': {'nullValue': None},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_restored', restored, user_id='alice')
    assert_status("tripsV2/stops: Live stop with mergedInto null succeeds (200)", 200, code)

    # 9g. tripsV2: bad frameShots or mergedInto denied (403)
    tombstone = {'deletedAt': {'timestampValue': '2026-11-27T00:00:00Z'}}
    too_many_shots = {'mapValue': {'fields': {f'f{i}': {'mapValue': {'fields': {}}} for i in range(2001)}}}
    for doc_id, bad in [
        ('stop_shots_list', {'frameShots': {'arrayValue': {'values': [{'stringValue': 'x'}]}}}),
        ('stop_shots_null', {'frameShots': {'nullValue': None}}),
        ('stop_shots_scalar', {'frameShots': {'stringValue': 'x'}}),
        ('stop_shots_2001', {'frameShots': too_many_shots}),
        ('stop_merged_long', {**tombstone, 'mergedInto': {'stringValue': 'x' * 101}}),
        ('stop_merged_empty', {**tombstone, 'mergedInto': {'stringValue': ''}}),
        ('stop_merged_number', {**tombstone, 'mergedInto': {'integerValue': '7'}}),
        ('stop_merged_self', {**tombstone, 'mergedInto': {'stringValue': 'stop_merged_self'}}),
        ('stop_merged_live', {'mergedInto': {'stringValue': 'stop_1'}}),
        ('stop_merged_live_null', {'mergedInto': {'stringValue': 'stop_1'}, 'deletedAt': {'nullValue': None}}),
    ]:
        fields = {
            'id': {'stringValue': doc_id},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Bad Stop'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '1000'},
        }
        fields.update(bad)
        code, _ = api_request('POST', f'tripsV2/trip_v2_1/stops?documentId={doc_id}', {'fields': fields}, user_id='alice')
        assert_status(f"tripsV2/stops: {doc_id} denied (403)", 403, code)

    # 10. tripsV2: Member creating schedule item succeeds
    item_data = {
        'fields': {
            'id': {'stringValue': 'item_1'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'stopId': {'stringValue': 'stop_1'},
            'dayId': {'stringValue': 'day_1'},
            'sortKey': {'stringValue': 'a0'},
            'stayMinutes': {'integerValue': '60'},
            'transitMinutes': {'integerValue': '15'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/schedule_items?documentId=item_1', item_data, user_id='alice')
    assert_status("tripsV2/schedule_items: Member create item succeeds (200)", 200, code)

    # 11. tripsV2: Direct delete on subcollection denied
    code, _ = api_request('DELETE', 'tripsV2/trip_v2_1/stops/stop_1', user_id='alice')
    assert_status("tripsV2/stops: Direct delete denied (403)", 403, code)

    # 12. tripsV2: LWW update with newer timestamp succeeds
    update_data = {
        'fields': {
            'id': {'stringValue': 'stop_1'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Toyosato School Renovated'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '2000'}, # Newer
        }
    }
    code, _ = api_request('PATCH', 'tripsV2/trip_v2_1/stops/stop_1', update_data, user_id='alice')
    assert_status("tripsV2: LWW newer update succeeds (200)", 200, code)

    # 13. tripsV2: LWW update with older timestamp denied
    stale_update_data = {
        'fields': {
            'id': {'stringValue': 'stop_1'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Toyosato School Stale'},
            'addedBy': {'stringValue': 'alice'},
            'updatedAt': {'integerValue': '500'}, # Older than 2000
        }
    }
    code, _ = api_request('PATCH', 'tripsV2/trip_v2_1/stops/stop_1', stale_update_data, user_id='alice')
    assert_status("tripsV2: LWW stale update denied (403)", 403, code)

    # =========================================================================
    # STAGE 4 RBAC & INVITE TESTS
    # =========================================================================
    print("\n--- Testing Stage 4 RBAC & Invites ---")

    # 14. Owner adds self as member doc under tripsV2/{tripId}/members/{ownerUid}
    alice_member_data = {
        'fields': {
            'userId': {'stringValue': 'alice'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'owner'},
            'displayName': {'stringValue': 'Alice'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/members?documentId=alice', alice_member_data, user_id='alice')
    assert_status("Stage 4: Owner can add self as owner member (200)", 200, code)

    # 15. Owner creates an invite for role 'viewer'
    now_epoch = int(time.time())
    expires_in_7_days = now_epoch + 7 * 86400
    invite_token = 'token_viewer_abc'
    invite_data = {
        'fields': {
            'token': {'stringValue': invite_token},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'createdBy': {'stringValue': 'alice'},
            'isRevoked': {'booleanValue': False},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(expires_in_7_days))}'},
            'tripTitle': {'stringValue': 'Kyoto Pilgrimage'},
        }
    }
    code, _ = api_request('POST', f'invites?documentId={invite_token}', invite_data, user_id='alice')
    assert_status("Stage 4: Owner can create invite (200)", 200, code)

    # 15b. Non-member intruder CANNOT forge an invite for trip_v2_1
    forged_invite = {
        'fields': {
            'token': {'stringValue': 'forged_token'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'intruder_bob'},
            'isRevoked': {'booleanValue': False},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(expires_in_7_days))}'},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=forged_token', forged_invite, user_id='intruder_bob')
    assert_status("Stage 4: Non-member cannot create invite for trip (403)", 403, code)

    # 16. Unauthenticated or outsider can read exact invite preview by token, but cannot list all invites
    code, resp = api_request('GET', f'invites/{invite_token}', user_id='charlie')
    assert_status("Stage 4: Any user can read invite preview by token (200)", 200, code)
    code, _ = api_request('GET', 'invites', user_id='charlie')
    assert_status("Stage 4: Listing all invites is denied (403)", 403, code)

    # 17. Charlie joins trip using the invite token to become 'viewer'
    charlie_member_data = {
        'fields': {
            'userId': {'stringValue': 'charlie'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'inviteToken': {'stringValue': invite_token},
            'displayName': {'stringValue': 'Charlie'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/members?documentId=charlie', charlie_member_data, user_id='charlie')
    assert_status("Stage 4: Charlie joins via valid invite token (200)", 200, code)

    # 18. Charlie as 'viewer' can read trip stops
    code, _ = api_request('GET', 'tripsV2/trip_v2_1/stops/stop_1', user_id='charlie')
    assert_status("Stage 4: Charlie (viewer) can read stops (200)", 200, code)

    # 19. Charlie as 'viewer' ATTEMPTS to create a new stop -> MUST BE DENIED (403)
    viewer_stop_data = {
        'fields': {
            'id': {'stringValue': 'stop_viewer_forbidden'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:999'},
            'name': {'stringValue': 'Viewer Cannot Add'},
            'addedBy': {'stringValue': 'charlie'},
            'updatedAt': {'integerValue': '3000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_viewer_forbidden', viewer_stop_data, user_id='charlie')
    assert_status("Stage 4: Charlie (viewer) cannot create stop (403)", 403, code)

    # 19b. Charlie as 'viewer' ATTEMPTS to merge a stop (tombstone with mergedInto) -> DENIED (403)
    viewer_merge = {
        'fields': {
            'id': {'stringValue': 'stop_viewer_merge'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'placeKey': {'stringValue': 'anitabi:42'},
            'name': {'stringValue': 'Viewer Cannot Merge'},
            'mergedInto': {'stringValue': 'stop_1'},
            'deletedAt': {'timestampValue': '2026-11-27T00:00:00Z'},
            'addedBy': {'stringValue': 'charlie'},
            'updatedAt': {'integerValue': '3000'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_viewer_merge', viewer_merge, user_id='charlie')
    assert_status("Stage 4: Charlie (viewer) cannot write a merged stop's tombstone (403)", 403, code)

    # 20. Alice (Owner) promotes Charlie to 'editor'
    promote_charlie_data = {
        'fields': {
            'userId': {'stringValue': 'charlie'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'editor'},
            'displayName': {'stringValue': 'Charlie'},
        }
    }
    code, _ = api_request('PATCH', 'tripsV2/trip_v2_1/members/charlie', promote_charlie_data, user_id='alice')
    assert_status("Stage 4: Owner can promote member to editor (200)", 200, code)

    # 21. Now as 'editor', Charlie creates a stop -> SUCCEEDS (200)
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/stops?documentId=stop_viewer_forbidden', viewer_stop_data, user_id='charlie')
    assert_status("Stage 4: Charlie (promoted to editor) can create stop (200)", 200, code)

    # 22. Charlie as editor tries to kick Alice (Owner) -> MUST BE DENIED (403)
    code, _ = api_request('DELETE', 'tripsV2/trip_v2_1/members/alice', user_id='charlie')
    assert_status("Stage 4: Non-owner cannot kick owner (403)", 403, code)

    # 23. Alice revokes the invite token
    revoke_data = {
        'fields': {
            'token': {'stringValue': invite_token},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'createdBy': {'stringValue': 'alice'},
            'isRevoked': {'booleanValue': True},
        }
    }
    code, _ = api_request('PATCH', f'invites/{invite_token}?updateMask.fieldPaths=isRevoked', revoke_data, user_id='alice')
    assert_status("Stage 4: Owner can revoke invite (200)", 200, code)

    # 24. New user David tries to join with revoked invite -> MUST BE DENIED (403)
    david_member_data = {
        'fields': {
            'userId': {'stringValue': 'david'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'inviteToken': {'stringValue': invite_token},
            'displayName': {'stringValue': 'David'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_v2_1/members?documentId=david', david_member_data, user_id='david')
    assert_status("Stage 4: Join with revoked invite denied (403)", 403, code)

    # 25. Charlie leaves trip (self-delete from members) -> SUCCEEDS (200)
    code, _ = api_request('DELETE', 'tripsV2/trip_v2_1/members/charlie', user_id='charlie')
    assert_status("Stage 4: Non-owner member can leave trip (200)", 200, code)

    # 26. Alice (sole owner) tries to self-delete from members -> DENIED (403)
    code, _ = api_request('DELETE', 'tripsV2/trip_v2_1/members/alice', user_id='alice')
    assert_status("Stage 4: Owner cannot leave without transferring ownership (403)", 403, code)

    # 27. Invite with > 7 days expiry is denied (403)
    expires_in_30_days = int(time.time() + 30 * 86400)
    invalid_expiry_invite = {
        'fields': {
            'token': {'stringValue': 'token_long_expiry'},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'createdBy': {'stringValue': 'alice'},
            'isRevoked': {'booleanValue': False},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(expires_in_30_days))}'},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=token_long_expiry', invalid_expiry_invite, user_id='alice')
    assert_status("Stage 4: Invite with expiry > 7 days is denied (403)", 403, code)

    # 28. Short code create pointing to existing valid invite succeeds (200)
    code_data = {
        'fields': {
            'token': {'stringValue': invite_token},
        }
    }
    code, _ = api_request('POST', 'invite_codes?documentId=CODE42', code_data, user_id='alice')
    assert_status("Stage 4: Short code create pointing to owned invite succeeds (200)", 200, code)

    # 29. Short code delete by non-owner intruder is denied (403)
    code, _ = api_request('DELETE', 'invite_codes/CODE42', user_id='intruder_bob')
    assert_status("Stage 4: Intruder cannot delete short code (403)", 403, code)

    # 30. Short code delete by owner succeeds (200)
    code, _ = api_request('DELETE', 'invite_codes/CODE42', user_id='alice')
    assert_status("Stage 4: Owner can delete short code (200)", 200, code)

    # 31. Alice unshares trip to private -> former members cannot read trip (403)
    unshare_patch = {
        'fields': {
            'sharing': {'stringValue': 'private'},
            'members': {'arrayValue': {'values': [{'stringValue': 'alice'}]}},
            'updatedAt': {'integerValue': '5000'},
        }
    }
    code, _ = api_request('PATCH', 'tripsV2/trip_v2_1?updateMask.fieldPaths=sharing&updateMask.fieldPaths=members&updateMask.fieldPaths=updatedAt', unshare_patch, user_id='alice')
    assert_status("Stage 4: Owner can unshare trip (200)", 200, code)

    # 32. Charlie (former member) reads unshared trip -> DENIED (403)
    code, _ = api_request('GET', 'tripsV2/trip_v2_1', user_id='charlie')
    assert_status("Stage 4: Former member cannot read unshared private trip (403)", 403, code)

    # 33. Repro H: Editor attempts to take over trip ownership (patch ownerId) -> DENIED (403)
    takeover_patch = {
        'fields': {
            'ownerId': {'stringValue': 'charlie'},
            'updatedAt': {'integerValue': '6000'},
        }
    }
    code, _ = api_request('PATCH', 'tripsV2/trip_v2_1?updateMask.fieldPaths=ownerId&updateMask.fieldPaths=updatedAt', takeover_patch, user_id='charlie')
    assert_status("Stage 4 (Repro H): Editor cannot take over trip ownership (403)", 403, code)

    # 34. Repro I: Invite expiry update > 7 days is denied (403)
    far_future_expiry = int(time.time() + 365 * 86400)
    extend_invite_patch = {
        'fields': {
            'token': {'stringValue': invite_token},
            'tripId': {'stringValue': 'trip_v2_1'},
            'role': {'stringValue': 'viewer'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(far_future_expiry))}'},
        }
    }
    code, _ = api_request('PATCH', f'invites/{invite_token}?updateMask.fieldPaths=expiresAt', extend_invite_patch, user_id='alice')
    assert_status("Stage 4 (Repro I): Invite expiry update > 7 days is denied (403)", 403, code)

    # 35. Repro G: Removed editor rejoins with own invite is denied (403)
    trip_g_data = {
        'fields': {
            'id': {'stringValue': 'trip_g1'},
            'title': {'stringValue': 'Trip G'},
            'ownerId': {'stringValue': 'alice'},
            'sharing': {'stringValue': 'group'},
            'members': {'arrayValue': {'values': [{'stringValue': 'alice'}]}},
            'dayCount': {'integerValue': '1'},
            'updatedAt': {'integerValue': '1000'},
        }
    }
    api_request('POST', 'tripsV2?documentId=trip_g1', trip_g_data, user_id='alice')
    alice_member = {
        'fields': {
            'userId': {'stringValue': 'alice'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'owner'},
            'displayName': {'stringValue': 'Alice'},
        }
    }
    api_request('POST', 'tripsV2/trip_g1/members?documentId=alice', alice_member, user_id='alice')

    # Alice creates editor invite for Bob
    g_invite_token = 'token_g_edit'
    g_invite = {
        'fields': {
            'token': {'stringValue': g_invite_token},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'alice'},
            'isRevoked': {'booleanValue': False},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(int(time.time() + 86400)))}'},
        }
    }
    api_request('POST', f'invites?documentId={g_invite_token}', g_invite, user_id='alice')

    # Bob joins as editor
    bob_member = {
        'fields': {
            'userId': {'stringValue': 'bob'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'inviteToken': {'stringValue': g_invite_token},
            'displayName': {'stringValue': 'Bob'},
        }
    }
    api_request('POST', 'tripsV2/trip_g1/members?documentId=bob', bob_member, user_id='bob')

    # Bob creates his own invite
    bob_invite_token = 'token_g_bob'
    bob_invite = {
        'fields': {
            'token': {'stringValue': bob_invite_token},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'bob'},
            'isRevoked': {'booleanValue': False},
            'expiresAt': {'timestampValue': f'{time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(int(time.time() + 86400)))}'},
        }
    }
    api_request('POST', f'invites?documentId={bob_invite_token}', bob_invite, user_id='bob')

    # Alice removes Bob
    api_request('DELETE', 'tripsV2/trip_g1/members/bob', user_id='alice')

    # Bob attempts to rejoin using the invite he created -> MUST BE DENIED (403)
    bob_rejoin = {
        'fields': {
            'userId': {'stringValue': 'bob'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'inviteToken': {'stringValue': bob_invite_token},
            'displayName': {'stringValue': 'Bob'},
        }
    }
    code, _ = api_request('POST', 'tripsV2/trip_g1/members?documentId=bob', bob_rejoin, user_id='bob')
    assert_status("Stage 4 (Repro G): Removed editor cannot rejoin with own invite (403)", 403, code)

    # 44. tripsV2 query (Issue #89): structuredQuery with members array-contains
    def run_trip_query(member_uid, user_id=None):
        q = {
            'structuredQuery': {
                'from': [{'collectionId': 'tripsV2'}],
            }
        }
        if member_uid is not None:
            q['structuredQuery']['where'] = {
                'fieldFilter': {
                    'field': {'fieldPath': 'members'},
                    'op': 'ARRAY_CONTAINS',
                    'value': {'stringValue': member_uid}
                }
            }
        return api_request('POST', ':runQuery', q, user_id=user_id)

    # alice queries for herself (has trips) -> 200
    code, resp = run_trip_query('alice', user_id='alice')
    assert_status("tripsV2 query: Alice querying own trips succeeds (200)", 200, code, resp=resp)

    # charlie queries for himself (has no trips) -> 200
    code, resp = run_trip_query('charlie', user_id='charlie')
    assert_status("tripsV2 query: Charlie querying own empty trips succeeds (200)", 200, code, resp=resp)

    # intruder_bob querying for alice's trips -> 403
    code, resp = run_trip_query('alice', user_id='intruder_bob')
    assert_status("tripsV2 query: Intruder querying another user's trips denied (403)", 403, code, resp=resp)

    # unauthenticated query -> 403
    code, resp = run_trip_query('alice', user_id=None)
    assert_status("tripsV2 query: Unauthenticated query denied (403)", 403, code, resp=resp)

    # unconstrained query (all trips without members filter) -> 403
    code, resp = run_trip_query(None, user_id='alice')
    assert_status("tripsV2 query: Unconstrained query without members filter denied (403)", 403, code, resp=resp)

    # ==========================================
    # 45. Security Hardening (PR #102) Checks
    # ==========================================
    # (a) Anonymous token checks
    code, _ = api_request('POST', 'tripsV2?documentId=anon_trip', {
        'fields': {
            'id': {'stringValue': 'anon_trip'},
            'ownerId': {'stringValue': 'anon_user'},
            'members': {'arrayValue': {'values': [{'stringValue': 'anon_user'}]}},
        }
    }, user_id='anon_user', sign_in_provider='anonymous')
    assert_status("PR #102: Anonymous user denied creating tripV2 (403)", 403, code)

    code, _ = api_request('GET', 'tripsV2/trip_g1', user_id='anon_user', sign_in_provider='anonymous')
    assert_status("PR #102: Anonymous user denied reading tripV2 (403)", 403, code)

    code, _ = api_request('GET', 'trips/missing_legacy_trip_xyz', user_id='alice')
    assert_status("PR #102: Missing legacy trip document lookup returns 403 (no 404 probing)", 403, code)

    # (b) Bounds checks: tripTitle 300 vs 301
    future_time = time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime(time.time() + 3600 * 24 * 3))
    valid_invite_300 = {
        'fields': {
            'token': {'stringValue': 'token_title_300'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
            'tripTitle': {'stringValue': 'A' * 300},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=token_title_300', valid_invite_300, user_id='alice')
    assert_status("PR #102: Invite with tripTitle of 300 chars succeeds (200)", 200, code)

    invalid_invite_301 = {
        'fields': {
            'token': {'stringValue': 'token_title_301'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
            'tripTitle': {'stringValue': 'A' * 301},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=token_title_301', invalid_invite_301, user_id='alice')
    assert_status("PR #102: Invite with tripTitle of 301 chars denied (403)", 403, code)

    # (c) Bounds checks: emailAllowlist 100 vs 101
    valid_allowlist_100 = {
        'fields': {
            'token': {'stringValue': 'token_allowlist_100'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
            'emailAllowlist': {'arrayValue': {'values': [{'stringValue': f'user{i}@test.com'} for i in range(100)]}},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=token_allowlist_100', valid_allowlist_100, user_id='alice')
    assert_status("PR #102: Invite with emailAllowlist of 100 items succeeds (200)", 200, code)

    invalid_allowlist_101 = {
        'fields': {
            'token': {'stringValue': 'token_allowlist_101'},
            'tripId': {'stringValue': 'trip_g1'},
            'role': {'stringValue': 'editor'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
            'emailAllowlist': {'arrayValue': {'values': [{'stringValue': f'user{i}@test.com'} for i in range(101)]}},
        }
    }
    code, _ = api_request('POST', 'invites?documentId=token_allowlist_101', invalid_allowlist_101, user_id='alice')
    assert_status("PR #102: Invite with emailAllowlist of 101 items denied (403)", 403, code)

    # (d) Spoofed short code createdBy
    spoofed_code_data = {
        'fields': {
            'code': {'stringValue': 'SPOOF1'},
            'token': {'stringValue': 'token_title_300'},
            'tripId': {'stringValue': 'trip_g1'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
        }
    }
    code, _ = api_request('POST', 'invite_codes?documentId=SPOOF1', spoofed_code_data, user_id='attacker_bob')
    assert_status("PR #102: Attacker cannot create invite_code with spoofed createdBy (403)", 403, code)

    valid_code_data = {
        'fields': {
            'code': {'stringValue': 'VALID1'},
            'token': {'stringValue': 'token_title_300'},
            'tripId': {'stringValue': 'trip_g1'},
            'createdBy': {'stringValue': 'alice'},
            'expiresAt': {'timestampValue': future_time},
        }
    }
    code, _ = api_request('POST', 'invite_codes?documentId=VALID1', valid_code_data, user_id='alice')
    assert_status("PR #102: Creator can create invite_code with own createdBy (200)", 200, code)
    # 46. invites query: the Members tab lists the invites you made for a trip
    def run_invite_query(trip_id=None, created_by=None, user_id=None):
        filters = [
            {'fieldFilter': {'field': {'fieldPath': field}, 'op': 'EQUAL', 'value': {'stringValue': value}}}
            for field, value in (('tripId', trip_id), ('createdBy', created_by)) if value is not None
        ]
        q = {'structuredQuery': {'from': [{'collectionId': 'invites'}]}}
        if len(filters) == 1:
            q['structuredQuery']['where'] = filters[0]
        elif filters:
            q['structuredQuery']['where'] = {'compositeFilter': {'op': 'AND', 'filters': filters}}
        return api_request('POST', ':runQuery', q, user_id=user_id)

    code, resp = run_invite_query('trip_v2_1', 'alice', user_id='alice')
    assert_status("invites query: Alice listing her own invites for a trip succeeds (200)", 200, code, resp=resp)
    found = [r['document']['name'].rsplit('/', 1)[-1] for r in resp if 'document' in r] if code == 200 else []
    assert_status("invites query: Alice's list includes her invite", True, invite_token in found, resp=resp)

    code, resp = run_invite_query('trip_v2_1', 'alice', user_id='charlie')
    assert_status("invites query: Listing someone else's invites is denied (403)", 403, code, resp=resp)

    code, resp = run_invite_query('trip_v2_1', None, user_id='alice')
    assert_status("invites query: Listing a trip's invites without the createdBy filter is denied (403)", 403, code, resp=resp)

    code, resp = run_invite_query(None, 'alice', user_id=None)
    assert_status("invites query: Unauthenticated listing is denied (403)", 403, code, resp=resp)

    # =========================================================================
    # DOCUMENT ID INTEGRITY: data.id must equal the document path ID
    # The sync engine keys local writes on data.id, so a mismatched id would
    # let one trip's editor overwrite another trip on every member's device.
    # =========================================================================
    print("\n--- Testing document id integrity ---")

    def trip_doc(doc_id_field, owner='alice', title='ID Integrity Trip'):
        fields = {
            'title': {'stringValue': title},
            'ownerId': {'stringValue': owner},
            'sharing': {'stringValue': 'group'},
            'members': {'arrayValue': {'values': [{'stringValue': owner}]}},
            'dayCount': {'integerValue': '1'},
            'updatedAt': {'integerValue': '1000'},
        }
        if doc_id_field is not None:
            fields['id'] = {'stringValue': doc_id_field}
        return {'fields': fields}

    # 47. Create with a spoofed id (points at another trip) is denied
    code, resp = api_request('POST', 'tripsV2?documentId=trip_idspoof', trip_doc('trip_v2_1'), user_id='mallory')
    assert_status("id integrity: trip create with id != path is denied (403)", 403, code, resp=resp)

    # 48. Create with a matching id succeeds (legit clients unaffected)
    code, resp = api_request('POST', 'tripsV2?documentId=trip_idok', trip_doc('trip_idok', owner='mallory'), user_id='mallory')
    assert_status("id integrity: trip create with id == path succeeds (200)", 200, code, resp=resp)
    owner_member = {'fields': {
        'userId': {'stringValue': 'mallory'}, 'tripId': {'stringValue': 'trip_idok'},
        'role': {'stringValue': 'owner'}, 'displayName': {'stringValue': 'Mallory'},
    }}
    code, resp = api_request('POST', 'tripsV2/trip_idok/members?documentId=mallory', owner_member, user_id='mallory')
    assert_status("id integrity: owner adds self as member (200)", 200, code, resp=resp)

    # 49. Create without an id field is still allowed (backward compatible)
    code, resp = api_request('POST', 'tripsV2?documentId=trip_noid', trip_doc(None, owner='mallory'), user_id='mallory')
    assert_status("id integrity: trip create without id field succeeds (200)", 200, code, resp=resp)

    # 50. Even the owner cannot rewrite id to point at another trip
    code, resp = api_request('PATCH', 'tripsV2/trip_idok?updateMask.fieldPaths=id',
                             {'fields': {'id': {'stringValue': 'trip_v2_1'}}}, user_id='mallory')
    assert_status("id integrity: trip update re-pointing id is denied (403)", 403, code, resp=resp)

    # 51. Non-string id is denied
    code, resp = api_request('PATCH', 'tripsV2/trip_idok?updateMask.fieldPaths=id',
                             {'fields': {'id': {'integerValue': '123'}}}, user_id='mallory')
    assert_status("id integrity: trip update with non-string id is denied (403)", 403, code, resp=resp)

    # 52. Ordinary metadata update still works
    code, resp = api_request('PATCH', 'tripsV2/trip_idok?updateMask.fieldPaths=title&updateMask.fieldPaths=updatedAt',
                             {'fields': {'title': {'stringValue': 'Renamed'}, 'updatedAt': {'integerValue': '2000'}}}, user_id='mallory')
    assert_status("id integrity: legit trip update succeeds (200)", 200, code, resp=resp)

    # 53-58. Subcollections: spoofed id denied, matching id allowed
    sub_cases = [
        ('days', {'sortKey': {'stringValue': 'a0'}}),
        ('stops', {'placeKey': {'stringValue': 'anitabi:1'}, 'name': {'stringValue': 'S'}, 'addedBy': {'stringValue': 'mallory'}}),
        ('schedule_items', {'stopId': {'stringValue': 's'}, 'dayId': {'stringValue': 'd'}, 'sortKey': {'stringValue': 'a0'}}),
    ]
    for coll, extra in sub_cases:
        base = {'tripId': {'stringValue': 'trip_idok'}, 'updatedAt': {'integerValue': '1000'}, **extra}
        spoof = {'fields': {**base, 'id': {'stringValue': f'{coll}_victim'}}}
        code, resp = api_request('POST', f'tripsV2/trip_idok/{coll}?documentId={coll}_mine', spoof, user_id='mallory')
        assert_status(f"id integrity: {coll} create with id != path is denied (403)", 403, code, resp=resp)
        ok = {'fields': {**base, 'id': {'stringValue': f'{coll}_mine'}}}
        code, resp = api_request('POST', f'tripsV2/trip_idok/{coll}?documentId={coll}_mine', ok, user_id='mallory')
        assert_status(f"id integrity: {coll} create with id == path succeeds (200)", 200, code, resp=resp)

    # 59. Unicode / emoji ids: equality is exact, so a look-alike is still denied
    code, resp = api_request('POST', 'tripsV2/trip_idok/stops?documentId=%E6%97%85', 
                             {'fields': {'id': {'stringValue': '旅 '}, 'tripId': {'stringValue': 'trip_idok'},
                                         'name': {'stringValue': 'x'}, 'updatedAt': {'integerValue': '1000'}}}, user_id='mallory')
    assert_status("id integrity: id with trailing space vs path is denied (403)", 403, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_idok/stops?documentId=%E6%97%85',
                             {'fields': {'id': {'stringValue': '旅'}, 'tripId': {'stringValue': 'trip_idok'},
                                         'name': {'stringValue': 'x'}, 'updatedAt': {'integerValue': '1000'}}}, user_id='mallory')
    assert_status("id integrity: unicode id equal to path succeeds (200)", 200, code, resp=resp)

    print("\n--- Testing the trash's TTL (expireAt), owner-only trip deletion and the activity log ---")

    def ts(offset_days):
        return {'timestampValue': time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(int(time.time()) + int(offset_days * 86400)))}

    def patch(path, fields, user):
        mask = '&'.join(f'updateMask.fieldPaths={k}' for k in fields)
        return api_request('PATCH', f'{path}?{mask}', {'fields': fields}, user_id=user)

    # A shared trip owned by tina, with eddie as an editor and vic as a viewer.
    code, resp = api_request('POST', 'tripsV2?documentId=trip_ttl', {'fields': {
        'id': {'stringValue': 'trip_ttl'}, 'title': {'stringValue': 'TTL'}, 'ownerId': {'stringValue': 'tina'},
        'sharing': {'stringValue': 'group'}, 'members': {'arrayValue': {'values': [{'stringValue': 'tina'}]}},
        'updatedAt': {'integerValue': '1000'}}}, user_id='tina')
    assert_status("TTL: owner creates trip_ttl (200)", 200, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/members?documentId=tina', {'fields': {
        'userId': {'stringValue': 'tina'}, 'tripId': {'stringValue': 'trip_ttl'}, 'role': {'stringValue': 'owner'},
        'displayName': {'stringValue': 'Tina'}}}, user_id='tina')
    assert_status("TTL: owner member doc (200)", 200, code, resp=resp)
    for who, role in [('eddie', 'editor'), ('vic', 'viewer')]:
        token = f'token_ttl_{who}'
        code, resp = api_request('POST', f'invites?documentId={token}', {'fields': {
            'token': {'stringValue': token}, 'tripId': {'stringValue': 'trip_ttl'}, 'role': {'stringValue': role},
            'createdBy': {'stringValue': 'tina'}, 'isRevoked': {'booleanValue': False},
            'expiresAt': ts(6), 'tripTitle': {'stringValue': 'TTL'}}}, user_id='tina')
        assert_status(f"TTL: invite for {who} (200)", 200, code, resp=resp)
        code, resp = api_request('POST', f'tripsV2/trip_ttl/members?documentId={who}', {'fields': {
            'userId': {'stringValue': who}, 'tripId': {'stringValue': 'trip_ttl'}, 'role': {'stringValue': role},
            'inviteToken': {'stringValue': token}, 'displayName': {'stringValue': who}}}, user_id=who)
        assert_status(f"TTL: {who} joins as {role} (200)", 200, code, resp=resp)

    stop_path = 'tripsV2/trip_ttl/stops/stop_ttl'
    code, resp = api_request('POST', 'tripsV2/trip_ttl/stops?documentId=stop_ttl', {'fields': {
        'id': {'stringValue': 'stop_ttl'}, 'tripId': {'stringValue': 'trip_ttl'}, 'name': {'stringValue': 'Uji Bridge'},
        'placeKey': {'stringValue': 'anitabi:1'}, 'updatedAt': {'integerValue': '1000'}, 'updatedBy': {'stringValue': 'tina'},
        'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None}}}, user_id='tina')
    assert_status("TTL: live stop with expireAt null (200)", 200, code, resp=resp)

    code, resp = patch(stop_path, {'expireAt': ts(30), 'updatedAt': {'integerValue': '2000'},
                                   'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("TTL: expireAt on a live stop is denied (403)", 403, code, resp=resp)

    code, resp = patch(stop_path, {'deletedAt': ts(0), 'expireAt': ts(30), 'updatedAt': {'integerValue': '2000'},
                                   'updatedBy': {'stringValue': 'tina'}}, 'eddie')
    assert_status("TTL: expireAt written in someone else's name is denied (403)", 403, code, resp=resp)

    code, resp = patch(stop_path, {'deletedAt': ts(0), 'expireAt': ts(2), 'updatedAt': {'integerValue': '2000'},
                                   'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("TTL: expireAt sooner than 29 days is denied (403)", 403, code, resp=resp)

    code, resp = patch(stop_path, {'deletedAt': ts(0), 'expireAt': ts(30), 'updatedAt': {'integerValue': '2000'},
                                   'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("TTL: editor deletes the stop with expireAt in 30 days (200)", 200, code, resp=resp)

    code, resp = patch(stop_path, {'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None},
                                   'updatedAt': {'integerValue': '3000'}, 'updatedBy': {'stringValue': 'vic'}}, 'vic')
    assert_status("TTL: viewer cannot restore (403)", 403, code, resp=resp)

    code, resp = patch(stop_path, {'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None},
                                   'updatedAt': {'integerValue': '3000'}, 'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("TTL: editor restores the stop, clearing expireAt (200)", 200, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': ts(0), 'expireAt': ts(30), 'updatedAt': {'integerValue': '2000'},
                                            'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("Trip deletion: editor cannot delete the trip (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'title': {'stringValue': 'TTL renamed'}, 'deletedAt': {'nullValue': None},
                                            'updatedAt': {'integerValue': '2000'}, 'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("Trip deletion: editor can still rename a live trip (200)", 200, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': ts(0), 'expireAt': ts(30), 'updatedAt': {'integerValue': '3000'},
                                            'updatedBy': {'stringValue': 'tina'}}, 'tina')
    assert_status("Trip deletion: owner deletes the trip (200)", 200, code, resp=resp)

    # Removing the fields (in the update mask, not in the body) is a restore too.
    code, resp = api_request('PATCH', 'tripsV2/trip_ttl?updateMask.fieldPaths=deletedAt&updateMask.fieldPaths=expireAt'
                             '&updateMask.fieldPaths=updatedAt&updateMask.fieldPaths=updatedBy',
                             {'fields': {'updatedAt': {'integerValue': '4000'}, 'updatedBy': {'stringValue': 'eddie'}}},
                             user_id='eddie')
    assert_status("Trip deletion: editor cannot restore the trip by removing deletedAt (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None},
                                            'updatedAt': {'integerValue': '4000'}, 'updatedBy': {'stringValue': 'eddie'}}, 'eddie')
    assert_status("Trip deletion: editor cannot restore the trip (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None},
                                            'updatedAt': {'integerValue': '4000'}, 'updatedBy': {'stringValue': 'tina'}}, 'tina')
    assert_status("Trip deletion: owner restores the trip (200)", 200, code, resp=resp)

    def activity(entry_id, actor, **over):
        fields = {
            'id': {'stringValue': entry_id}, 'tripId': {'stringValue': 'trip_ttl'}, 'actorId': {'stringValue': actor},
            'action': {'stringValue': 'remove_stop'}, 'entityType': {'stringValue': 'stop'},
            'entityId': {'stringValue': 'stop_ttl'}, 'summary': {'stringValue': 'removed Uji Bridge'},
            'createdAt': ts(0), 'expireAt': ts(30),
        }
        fields.update(over)
        return {'fields': fields}

    code, resp = api_request('POST', 'tripsV2/trip_ttl/activity?documentId=act_1', activity('act_1', 'eddie'), user_id='eddie')
    assert_status("Activity: editor appends an entry in their own name (200)", 200, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/activity?documentId=act_2', activity('act_2', 'tina'), user_id='eddie')
    assert_status("Activity: entry in someone else's name is denied (403)", 403, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/activity?documentId=act_3', activity('act_3', 'vic'), user_id='vic')
    assert_status("Activity: viewer cannot write entries (403)", 403, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/activity?documentId=act_4', activity('act_4', 'eddie', expireAt=ts(400)), user_id='eddie')
    assert_status("Activity: entry that never expires is denied (403)", 403, code, resp=resp)
    code, resp = patch('tripsV2/trip_ttl/activity/act_1', {'summary': {'stringValue': 'edited'}}, 'eddie')
    assert_status("Activity: entries can't be changed (403)", 403, code, resp=resp)
    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/activity/act_1', user_id='tina')
    assert_status("Activity: entries can't be deleted, even by the owner (403)", 403, code, resp=resp)
    code, resp = api_request('GET', 'tripsV2/trip_ttl/activity/act_1', user_id='vic')
    assert_status("Activity: a viewer reads the log (200)", 200, code, resp=resp)
    code, resp = api_request('GET', 'tripsV2/trip_ttl/activity/act_1', user_id='intruder_bob')
    assert_status("Activity: a non-member can't read it (403)", 403, code, resp=resp)

    print("\n--- Testing owner purge of expired tombstones and activity (Ticket #16) ---")

    def seed_doc(path, fields):
        code, resp = api_request('PATCH', path, {'fields': fields}, admin=True)
        assert_status(f"Purge seed: {path} (200)", 200, code, resp=resp)

    seed_doc('tripsV2/trip_ttl/days/day_exp', {
        'id': {'stringValue': 'day_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'sortKey': {'stringValue': 'z0'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(-35),
        'expireAt': ts(-5),
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_exp', {
        'id': {'stringValue': 'stop_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:exp'},
        'name': {'stringValue': 'Expired Stop'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(-35),
        'expireAt': ts(-5),
    })
    seed_doc('tripsV2/trip_ttl/schedule_items/item_exp', {
        'id': {'stringValue': 'item_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'dayId': {'stringValue': 'day_exp'},
        'stopId': {'stringValue': 'stop_exp'},
        'sortKey': {'stringValue': 'a0'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(-35),
        'expireAt': ts(-5),
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_live_no_exp', {
        'id': {'stringValue': 'stop_live_no_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:live1'},
        'name': {'stringValue': 'Live Stop No Expire'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'tina'},
        'deletedAt': {'nullValue': None},
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_live_with_exp', {
        'id': {'stringValue': 'stop_live_with_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:live2'},
        'name': {'stringValue': 'Live Stop Spoofed Expire'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'tina'},
        'deletedAt': {'nullValue': None},
        'expireAt': ts(-5),
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_fresh_tomb', {
        'id': {'stringValue': 'stop_fresh_tomb'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:fresh'},
        'name': {'stringValue': 'Fresh Tombstone'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(0),
        'expireAt': ts(30),
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_no_exp_tomb', {
        'id': {'stringValue': 'stop_no_exp_tomb'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:noexp'},
        'name': {'stringValue': 'Tombstone Missing Expire'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(-40),
    })
    seed_doc('tripsV2/trip_ttl/stops/stop_bad_exp_tomb', {
        'id': {'stringValue': 'stop_bad_exp_tomb'},
        'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:badexp'},
        'name': {'stringValue': 'Tombstone Int Expire'},
        'updatedAt': {'integerValue': '1000'},
        'updatedBy': {'stringValue': 'eddie'},
        'deletedAt': ts(-40),
        'expireAt': {'integerValue': '0'},
    })
    seed_doc('tripsV2/trip_ttl/activity/act_exp', {
        'id': {'stringValue': 'act_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'actorId': {'stringValue': 'eddie'},
        'action': {'stringValue': 'remove_stop'},
        'entityType': {'stringValue': 'stop'},
        'entityId': {'stringValue': 'stop_exp'},
        'summary': {'stringValue': 'removed Expired Stop'},
        'createdAt': ts(-35),
        'expireAt': ts(-5),
    })
    seed_doc('tripsV2/trip_ttl/activity/act_no_exp', {
        'id': {'stringValue': 'act_no_exp'},
        'tripId': {'stringValue': 'trip_ttl'},
        'actorId': {'stringValue': 'eddie'},
        'action': {'stringValue': 'remove_stop'},
        'entityType': {'stringValue': 'stop'},
        'entityId': {'stringValue': 'stop_exp'},
        'summary': {'stringValue': 'removed without expireAt'},
        'createdAt': ts(-35),
    })
    seed_doc('tripsV2/trip_exp_root', {
        'id': {'stringValue': 'trip_exp_root'},
        'title': {'stringValue': 'Expired Root'},
        'ownerId': {'stringValue': 'tina'},
        'sharing': {'stringValue': 'group'},
        'members': {'arrayValue': {'values': [{'stringValue': 'tina'}]}},
        'updatedAt': {'integerValue': '1000'},
        'deletedAt': ts(-35),
        'expireAt': ts(-5),
    })

    # Non-owners cannot delete expired docs
    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/stops/stop_exp')
    assert_status("Purge: unauthenticated cannot delete expired stop (403)", 403, code, resp=resp)
    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/stops/stop_exp', user_id='anon_user', sign_in_provider='anonymous')
    assert_status("Purge: anonymous cannot delete expired stop (403)", 403, code, resp=resp)
    for who in ('intruder_bob', 'vic', 'eddie'):
        code, resp = api_request('DELETE', 'tripsV2/trip_ttl/stops/stop_exp', user_id=who)
        assert_status(f"Purge: {who} cannot delete expired stop (403)", 403, code, resp=resp)
        code, resp = api_request('DELETE', 'tripsV2/trip_ttl/days/day_exp', user_id=who)
        assert_status(f"Purge: {who} cannot delete expired day (403)", 403, code, resp=resp)
        code, resp = api_request('DELETE', 'tripsV2/trip_ttl/schedule_items/item_exp', user_id=who)
        assert_status(f"Purge: {who} cannot delete expired schedule_item (403)", 403, code, resp=resp)
        code, resp = api_request('DELETE', 'tripsV2/trip_ttl/activity/act_exp', user_id=who)
        assert_status(f"Purge: {who} cannot delete expired activity (403)", 403, code, resp=resp)

    # Owner cannot delete live docs, non-expired docs, docs missing/non-timestamp expireAt, or root trip doc
    for label, path in [
        ('live stop without expireAt', 'tripsV2/trip_ttl/stops/stop_live_no_exp'),
        ('live stop with expired expireAt', 'tripsV2/trip_ttl/stops/stop_live_with_exp'),
        ('non-expired tombstone', 'tripsV2/trip_ttl/stops/stop_fresh_tomb'),
        ('tombstone missing expireAt', 'tripsV2/trip_ttl/stops/stop_no_exp_tomb'),
        ('tombstone with int expireAt', 'tripsV2/trip_ttl/stops/stop_bad_exp_tomb'),
        ('activity missing expireAt', 'tripsV2/trip_ttl/activity/act_no_exp'),
        ('expired deleted root trip', 'tripsV2/trip_exp_root'),
    ]:
        code, resp = api_request('DELETE', path, user_id='tina')
        assert_status(f"Purge: owner cannot delete {label} (403)", 403, code, resp=resp)

    # Owner CAN delete expired tombstones and expired activity
    for label, path in [
        ('expired day', 'tripsV2/trip_ttl/days/day_exp'),
        ('expired stop', 'tripsV2/trip_ttl/stops/stop_exp'),
        ('expired schedule_item', 'tripsV2/trip_ttl/schedule_items/item_exp'),
        ('expired activity', 'tripsV2/trip_ttl/activity/act_exp'),
    ]:
        code, resp = api_request('DELETE', path, user_id='tina')
        assert_status(f"Purge: owner deletes {label} (200)", 200, code, resp=resp)

    # =========================================================================
    # STAGE 2 SECURITY HARDENING REGRESSION TESTS
    # =========================================================================
    print("\n--- Testing Stage 2 Security Hardening ---")

    # 1. Editor deleting ownerId, sharing, or members via updateMask must be denied
    for field in ('ownerId', 'sharing', 'members'):
        code, resp = api_request(
            'PATCH',
            f'tripsV2/trip_ttl?updateMask.fieldPaths={field}&updateMask.fieldPaths=updatedAt',
            {'fields': {'updatedAt': {'integerValue': '5000'}}},
            user_id='eddie',
        )
        assert_status(f"Hardening: editor cannot delete {field} via updateMask (403)", 403, code, resp=resp)

    # 2. Editor injecting arbitrary UID into members array must be denied
    code, resp = patch(
        'tripsV2/trip_ttl',
        {
            'members': {'arrayValue': {'values': [
                {'stringValue': 'tina'},
                {'stringValue': 'eddie'},
                {'stringValue': 'vic'},
                {'stringValue': 'intruder_bob'},
            ]}},
            'updatedAt': {'integerValue': '5000'},
        },
        'eddie',
    )
    assert_status("Hardening: editor cannot inject non-member into members array (403)", 403, code, resp=resp)

    # 3. Editor updating trip title with unchanged ownerId/sharing/members succeeds
    code, resp = patch(
        'tripsV2/trip_ttl',
        {
            'title': {'stringValue': 'TTL Edited By Eddie'},
            'updatedAt': {'integerValue': '5000'},
        },
        'eddie',
    )
    assert_status("Hardening: editor can update title without mutating auth fields (200)", 200, code, resp=resp)

    # 4. Member doc spoofing (userId != memberUid, tripId != tripId) and length limits
    code, resp = api_request('POST', 'invites?documentId=token_ttl_fran', {'fields': {
        'token': {'stringValue': 'token_ttl_fran'}, 'tripId': {'stringValue': 'trip_ttl'}, 'role': {'stringValue': 'viewer'},
        'createdBy': {'stringValue': 'tina'}, 'isRevoked': {'booleanValue': False},
        'expiresAt': ts(6), 'emailAllowlist': {'nullValue': None}}}, user_id='tina')
    assert_status("Hardening: invite with explicit null emailAllowlist succeeds (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/members?documentId=fran', {'fields': {
        'userId': {'stringValue': 'tina'},
        'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'viewer'},
        'inviteToken': {'stringValue': 'token_ttl_fran'},
        'displayName': {'stringValue': 'Spoofed'},
    }}, user_id='fran')
    assert_status("Hardening: member create with spoofed userId denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/members?documentId=fran', {'fields': {
        'userId': {'stringValue': 'fran'},
        'tripId': {'stringValue': 'trip_other'},
        'role': {'stringValue': 'viewer'},
        'inviteToken': {'stringValue': 'token_ttl_fran'},
        'displayName': {'stringValue': 'Spoofed'},
    }}, user_id='fran')
    assert_status("Hardening: member create with mismatched tripId denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/members?documentId=fran', {'fields': {
        'userId': {'stringValue': 'fran'},
        'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'viewer'},
        'inviteToken': {'stringValue': 'token_ttl_fran'},
        'displayName': {'stringValue': 'A' * 201},
    }}, user_id='fran')
    assert_status("Hardening: member create with displayName > 200 chars denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/members?documentId=fran', {'fields': {
        'userId': {'stringValue': 'fran'},
        'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'viewer'},
        'inviteToken': {'stringValue': 'token_ttl_fran'},
        'displayName': {'stringValue': 'Fran'},
        'avatarUrl': {'stringValue': 'https://example.com/' + 'a' * 1000},
    }}, user_id='fran')
    assert_status("Hardening: member create with avatarUrl > 1000 chars denied (403)", 403, code, resp=resp)

    # Fran joins legitimately with null-allowlist invite (also testing null emailAllowlist join)
    fran_batch = {'writes': [
        {'update': {
            'name': 'projects/trip-planner-2775c/databases/(default)/documents/tripsV2/trip_ttl/members/fran',
            'fields': {
                'userId': {'stringValue': 'fran'},
                'tripId': {'stringValue': 'trip_ttl'},
                'role': {'stringValue': 'viewer'},
                'inviteToken': {'stringValue': 'token_ttl_fran'},
                'displayName': {'stringValue': 'Fran'},
            },
        }},
        {'transform': {
            'document': 'projects/trip-planner-2775c/databases/(default)/documents/tripsV2/trip_ttl',
            'fieldTransforms': [{'fieldPath': 'members', 'appendMissingElements': {'values': [{'stringValue': 'fran'}]}}],
        }},
    ]}
    code, resp = api_request('POST', ':commit', fran_batch, user_id='fran')
    assert_status("Hardening: fran joins invite with explicit null emailAllowlist (200)", 200, code, resp=resp)

    # Fran tries to spoof userId on self-update -> 403
    code, resp = patch('tripsV2/trip_ttl/members/fran', {'userId': {'stringValue': 'tina'}}, 'fran')
    assert_status("Hardening: member update spoofing userId denied (403)", 403, code, resp=resp)

    # 5. Subcollections with mismatched tripId denied
    code, resp = api_request('POST', 'tripsV2/trip_ttl/days?documentId=day_x', {'fields': {
        'id': {'stringValue': 'day_x'}, 'tripId': {'stringValue': 'other_trip'}, 'sortKey': {'stringValue': 'a0'},
        'updatedAt': {'integerValue': '1000'}}}, user_id='eddie')
    assert_status("Hardening: day with mismatched tripId denied (403)", 403, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/stops?documentId=stop_x', {'fields': {
        'id': {'stringValue': 'stop_x'}, 'tripId': {'stringValue': 'other_trip'}, 'name': {'stringValue': 'X'},
        'placeKey': {'stringValue': 'anitabi:x'}, 'updatedAt': {'integerValue': '1000'}}}, user_id='eddie')
    assert_status("Hardening: stop with mismatched tripId denied (403)", 403, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_ttl/schedule_items?documentId=item_x', {'fields': {
        'id': {'stringValue': 'item_x'}, 'tripId': {'stringValue': 'other_trip'}, 'sortKey': {'stringValue': 'a0'},
        'updatedAt': {'integerValue': '1000'}}}, user_id='eddie')
    assert_status("Hardening: schedule_item with mismatched tripId denied (403)", 403, code, resp=resp)

    # 6. LWW bypass via omitting updatedAt in full document replace -> 403
    code, resp = api_request('PATCH', 'tripsV2/trip_ttl/stops/stop_ttl', {'fields': {
        'id': {'stringValue': 'stop_ttl'}, 'tripId': {'stringValue': 'trip_ttl'},
        'placeKey': {'stringValue': 'anitabi:1'}, 'name': {'stringValue': 'LWW Bypassed'},
        'updatedBy': {'stringValue': 'eddie'}}}, user_id='eddie')
    assert_status("Hardening: full overwrite omitting updatedAt cannot bypass LWW (403)", 403, code, resp=resp)

    # 7. isSelfMemberArraySync: duplicate UID stuffing and non-list members denied
    code, resp = patch('tripsV2/trip_ttl', {'members': {'arrayValue': {'values': [
        {'stringValue': 'tina'}, {'stringValue': 'fran'}, {'stringValue': 'fran'},
    ]}}}, 'fran')
    assert_status("Hardening: self-member sync with duplicate UID stuffing denied (403)", 403, code, resp=resp)
    code, resp = patch('tripsV2/trip_ttl', {'members': {'stringValue': 'not_a_list'}}, 'fran')
    assert_status("Hardening: self-member sync with non-list members denied (403)", 403, code, resp=resp)

    # 8. Joining a soft-deleted trip denied
    code, resp = api_request('POST', 'tripsV2?documentId=trip_softdel', {'fields': {
        'id': {'stringValue': 'trip_softdel'}, 'title': {'stringValue': 'SoftDel'},
        'ownerId': {'stringValue': 'tina'}, 'sharing': {'stringValue': 'group'},
        'members': {'arrayValue': {'values': [{'stringValue': 'tina'}]}},
        'updatedAt': {'integerValue': '1000'}}}, user_id='tina')
    assert_status("Hardening: owner creates trip_softdel (200)", 200, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_softdel/members?documentId=tina', {'fields': {
        'userId': {'stringValue': 'tina'}, 'tripId': {'stringValue': 'trip_softdel'},
        'role': {'stringValue': 'owner'}, 'displayName': {'stringValue': 'Tina'}}}, user_id='tina')
    assert_status("Hardening: owner adds member to trip_softdel (200)", 200, code, resp=resp)
    code, resp = api_request('POST', 'invites?documentId=token_softdel', {'fields': {
        'token': {'stringValue': 'token_softdel'}, 'tripId': {'stringValue': 'trip_softdel'},
        'role': {'stringValue': 'viewer'}, 'createdBy': {'stringValue': 'tina'},
        'isRevoked': {'booleanValue': False}, 'expiresAt': ts(6)}}, user_id='tina')
    assert_status("Hardening: owner creates invite for trip_softdel (200)", 200, code, resp=resp)
    code, resp = patch('tripsV2/trip_softdel', {
        'deletedAt': ts(0), 'expireAt': ts(30),
        'updatedAt': {'integerValue': '2000'}, 'updatedBy': {'stringValue': 'tina'}}, 'tina')
    assert_status("Hardening: owner soft-deletes trip_softdel (200)", 200, code, resp=resp)
    code, resp = api_request('POST', 'tripsV2/trip_softdel/members?documentId=david', {'fields': {
        'userId': {'stringValue': 'david'}, 'tripId': {'stringValue': 'trip_softdel'},
        'role': {'stringValue': 'viewer'}, 'inviteToken': {'stringValue': 'token_softdel'},
        'displayName': {'stringValue': 'David'}}}, user_id='david')
    assert_status("Hardening: cannot join a soft-deleted trip (403)", 403, code, resp=resp)

    # 9. Invite update: cannot un-revoke, and kicked editor cannot update own invite
    code, resp = api_request('POST', 'invites?documentId=token_eddie_made', {'fields': {
        'token': {'stringValue': 'token_eddie_made'}, 'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'viewer'}, 'createdBy': {'stringValue': 'eddie'},
        'isRevoked': {'booleanValue': False}, 'expiresAt': ts(6)}}, user_id='eddie')
    assert_status("Hardening: active editor creates own invite (200)", 200, code, resp=resp)
    code, resp = patch('invites/token_eddie_made', {'isRevoked': {'booleanValue': True}}, 'eddie')
    assert_status("Hardening: editor revokes own invite (200)", 200, code, resp=resp)
    code, resp = patch('invites/token_eddie_made', {'isRevoked': {'booleanValue': False}}, 'eddie')
    assert_status("Hardening: cannot un-revoke a revoked invite (403)", 403, code, resp=resp)
    # Create another invite by Eddie before Eddie gets kicked
    code, resp = api_request('POST', 'invites?documentId=token_eddie_active', {'fields': {
        'token': {'stringValue': 'token_eddie_active'}, 'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'viewer'}, 'createdBy': {'stringValue': 'eddie'},
        'isRevoked': {'booleanValue': False}, 'expiresAt': ts(6)}}, user_id='eddie')
    assert_status("Hardening: active editor creates second invite (200)", 200, code, resp=resp)
    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/members/eddie', user_id='tina')
    assert_status("Hardening: owner kicks editor (200)", 200, code, resp=resp)
    code, resp = patch('invites/token_eddie_active', {'expiresAt': ts(5)}, 'eddie')
    assert_status("Hardening: kicked editor cannot update old invite (403)", 403, code, resp=resp)

    # Re-seed eddie as editor on trip_ttl after Stage 2 kick test
    seed_doc('tripsV2/trip_ttl/members/eddie', {
        'userId': {'stringValue': 'eddie'},
        'tripId': {'stringValue': 'trip_ttl'},
        'role': {'stringValue': 'editor'},
    })

    # 13. Shared Trip Photos (Google Drive links; opt-in per photo)
    def photo_doc(photo_id, uploader, drive_file_id='driveFile_123', **over):
        fields = {
            'id': {'stringValue': photo_id},
            'tripId': {'stringValue': 'trip_ttl'},
            'placeKey': {'stringValue': 'anitabi:p1'},
            'stopId': {'stringValue': 'stop_ttl'},
            'driveFileId': {'stringValue': drive_file_id},
            'url': {'stringValue': f'https://drive.google.com/uc?export=download&id={drive_file_id}'},
            'uploadedBy': {'stringValue': uploader},
            'uploadedByName': {'stringValue': uploader.title()},
            'createdAt': ts(0),
            'updatedAt': ts(0),
        }
        fields.update(over)
        return {'fields': fields}

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_owner',
                             photo_doc('ph_owner', 'tina', drive_file_id='file_owner_1'), user_id='tina')
    assert_status("Trip Photos: owner can share a photo with canonical Drive URL (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_eddie_1',
                             photo_doc('ph_eddie_1', 'eddie', drive_file_id='file_eddie_1'), user_id='eddie')
    assert_status("Trip Photos: editor can share a photo in own name (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_eddie_2',
                             photo_doc('ph_eddie_2', 'eddie', drive_file_id='file_eddie_2'), user_id='eddie')
    assert_status("Trip Photos: editor shares second photo for owner-delete test (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_vic',
                             photo_doc('ph_vic', 'vic', drive_file_id='file_vic_1'), user_id='vic')
    assert_status("Trip Photos: viewer cannot share a photo (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_bob',
                             photo_doc('ph_bob', 'intruder_bob', drive_file_id='file_bob_1'), user_id='intruder_bob')
    assert_status("Trip Photos: outsider cannot share a photo (403)", 403, code, resp=resp)

    code, resp = api_request('GET', 'tripsV2/trip_ttl/photos/ph_eddie_1', user_id='vic')
    assert_status("Trip Photos: viewer can read a shared photo (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'tripsV2/trip_ttl/photos', user_id='vic')
    assert_status("Trip Photos: viewer can list shared photos (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'tripsV2/trip_ttl/photos', user_id='intruder_bob')
    assert_status("Trip Photos: outsider cannot list shared photos (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_spoof',
                             photo_doc('ph_spoof', 'tina'), user_id='eddie')
    assert_status("Trip Photos: editor cannot spoof uploadedBy (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_bad_url',
                             photo_doc('ph_bad_url', 'eddie', url={'stringValue': 'https://evil.example/img.jpg'}),
                             user_id='eddie')
    assert_status("Trip Photos: non-Drive URL is denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_mismatch',
                             photo_doc('ph_mismatch', 'eddie', drive_file_id='file_A',
                                       url={'stringValue': 'https://drive.google.com/uc?export=download&id=file_B'}),
                             user_id='eddie')
    assert_status("Trip Photos: URL/driveFileId mismatch is denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_inj',
                             photo_doc('ph_inj', 'eddie', drive_file_id='abc&usp=sharing'),
                             user_id='eddie')
    assert_status("Trip Photos: driveFileId with URL metacharacters is denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_id_diff',
                             photo_doc('other_id', 'eddie'), user_id='eddie')
    assert_status("Trip Photos: id mismatch with document path is denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_trip_diff',
                             photo_doc('ph_trip_diff', 'eddie', tripId={'stringValue': 'other_trip'}), user_id='eddie')
    assert_status("Trip Photos: tripId mismatch with parent trip is denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_cap_over',
                             photo_doc('ph_cap_over', 'eddie', caption={'stringValue': '😀' * 251}), user_id='eddie')
    assert_status("Trip Photos: caption over 500 UTF-16 code units (251 emojis) is denied (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl/photos/ph_eddie_1',
                       {'caption': {'stringValue': 'Nice morning light'}, 'updatedAt': ts(1)}, 'eddie')
    assert_status("Trip Photos: uploader can update own caption with newer updatedAt (200)", 200, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl/photos/ph_eddie_1',
                       {'caption': {'stringValue': 'Stale'}, 'updatedAt': ts(0)}, 'eddie')
    assert_status("Trip Photos: stale updatedAt LWW update is denied (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl/photos/ph_eddie_1',
                       {'driveFileId': {'stringValue': 'file_hacked'},
                        'url': {'stringValue': 'https://drive.google.com/uc?export=download&id=file_hacked'},
                        'updatedAt': ts(2)}, 'eddie')
    assert_status("Trip Photos: uploader cannot swap driveFileId/url on update (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl/photos/ph_eddie_1',
                       {'caption': {'stringValue': 'Owner edit'}, 'updatedAt': ts(2)}, 'tina')
    assert_status("Trip Photos: another member (even owner) cannot overwrite uploader's metadata (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_owner', user_id='eddie')
    assert_status("Trip Photos: non-owner editor cannot delete owner's photo (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_owner', user_id='intruder_bob')
    assert_status("Trip Photos: outsider cannot delete photo (403)", 403, code, resp=resp)

    # Demote eddie to viewer and verify he can still remove his own shared photo
    code, resp = patch('tripsV2/trip_ttl/members/eddie', {'role': {'stringValue': 'viewer'}}, 'tina')
    assert_status("Trip Photos setup: owner demotes eddie to viewer (200)", 200, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_eddie_1', user_id='eddie')
    assert_status("Trip Photos: sharer can delete own photo even after demotion to viewer (200)", 200, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_eddie_2', user_id='tina')
    assert_status("Trip Photos: trip owner can delete any member's shared photo (200)", 200, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_eddie_2', user_id='eddie')
    assert_status("Trip Photos: deleting already-removed photo doc by member is idempotent (200)", 200, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_eddie_2', user_id='intruder_bob')
    assert_status("Trip Photos: outsider cannot delete non-existent photo doc (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl/members/eddie', {'role': {'stringValue': 'editor'}}, 'tina')
    assert_status("Trip Photos cleanup: restore eddie to editor (200)", 200, code, resp=resp)

    # Extra unknown fields and far-future updatedAt must be rejected
    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_extra',
                             photo_doc('ph_extra', 'eddie', evilField={'stringValue': 'spam'}), user_id='eddie')
    assert_status("Trip Photos: unknown extra field is denied by hasOnly (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_future',
                             photo_doc('ph_future', 'eddie', updatedAt=ts(30)), user_id='eddie')
    assert_status("Trip Photos: far-future updatedAt is denied (403)", 403, code, resp=resp)

    # Soft-deleted trip rejects photo writes
    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': ts(0), 'expireAt': ts(30),
                                            'updatedAt': {'integerValue': '5000'},
                                            'updatedBy': {'stringValue': 'tina'}}, 'tina')
    assert_status("Trip Photos setup: owner soft-deletes trip_ttl (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_in_deleted',
                             photo_doc('ph_in_deleted', 'eddie'), user_id='eddie')
    assert_status("Trip Photos: create on soft-deleted trip is denied (403)", 403, code, resp=resp)

    code, resp = patch('tripsV2/trip_ttl', {'deletedAt': {'nullValue': None}, 'expireAt': {'nullValue': None},
                                            'updatedAt': {'integerValue': '6000'},
                                            'updatedBy': {'stringValue': 'tina'}}, 'tina')
    assert_status("Trip Photos cleanup: owner restores trip_ttl (200)", 200, code, resp=resp)

    # Former kicked member can still delete their own photo doc while denied read
    code, resp = api_request('POST', 'tripsV2/trip_ttl/photos?documentId=ph_eddie_kick',
                             photo_doc('ph_eddie_kick', 'eddie', drive_file_id='file_eddie_kick'), user_id='eddie')
    assert_status("Trip Photos setup: eddie shares photo before leaving (200)", 200, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/members/eddie', user_id='eddie')
    assert_status("Trip Photos setup: eddie leaves trip_ttl (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'tripsV2/trip_ttl/photos/ph_eddie_kick', user_id='eddie')
    assert_status("Trip Photos: former member cannot read trip photo (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'tripsV2/trip_ttl/photos/ph_eddie_kick', user_id='eddie')
    assert_status("Trip Photos: former member can still delete own photo doc (200)", 200, code, resp=resp)

    # Private trip rejects photo writes even by owner
    code, resp = api_request('POST', 'tripsV2?documentId=trip_priv_ph', {'fields': {
        'id': {'stringValue': 'trip_priv_ph'}, 'title': {'stringValue': 'Private'},
        'ownerId': {'stringValue': 'tina'}, 'sharing': {'stringValue': 'private'},
        'members': {'arrayValue': {'values': [{'stringValue': 'tina'}]}},
        'updatedAt': {'integerValue': '1000'}}}, user_id='tina')
    assert_status("Trip Photos setup: create private trip (200)", 200, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_priv_ph/photos?documentId=ph_priv',
                             photo_doc('ph_priv', 'tina', tripId={'stringValue': 'trip_priv_ph'}), user_id='tina')
    assert_status("Trip Photos: private trip denies photo create (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'tripsV2/trip_priv_ph/photos?documentId=ph_priv',
                             photo_doc('ph_priv', 'tina', tripId={'stringValue': 'trip_priv_ph'}), user_id='tina')
    assert_status("Trip Photos: private trip denies photo create (403)", 403, code, resp=resp)

    # ==========================================
    # Section 6: User-Published Templates (v0.5.0)
    # ==========================================
    tpl_created_at = ts(0)

    def template_doc(tpl_code='K7MN2P', author='alice', **overrides):
        fields = {
            'code': {'stringValue': tpl_code},
            'format': {'integerValue': '1'},
            'authorId': {'stringValue': author},
            'authorName': {'stringValue': 'Alice'},
            'sourceTripHash': {'stringValue': 'a' * 64},
            'title': {'stringValue': 'Uji Pilgrimage'},
            'description': {'stringValue': 'Walking along Uji River'},
            'area': {'stringValue': 'Uji, Kyoto'},
            'anime': {'arrayValue': {'values': [{'stringValue': 'Hibike! Euphonium'}]}},
            'coverUrl': {'stringValue': 'https://image.anitabi.cn/points/42/sample.jpg'},
            'placeCount': {'integerValue': '2'},
            'frameCount': {'integerValue': '3'},
            'routeJson': {'stringValue': '{"format":1,"id":"K7MN2P","title":"Uji Pilgrimage","groups":[]}'},
            'copyCount': {'integerValue': '0'},
            'hidden': {'booleanValue': False},
            'createdAt': tpl_created_at,
            'updatedAt': tpl_created_at,
        }
        for k, v in overrides.items():
            if v is None:
                fields.pop(k, None)
            else:
                fields[k] = v
        return {'fields': fields}

    def run_template_query(field_path=None, op='EQUAL', val=None, user_id=None):
        q = {'structuredQuery': {'from': [{'collectionId': 'templates'}]}}
        if field_path is not None:
            q['structuredQuery']['where'] = {
                'fieldFilter': {
                    'field': {'fieldPath': field_path},
                    'op': op,
                    'value': val,
                }
            }
        return api_request('POST', ':runQuery', q, user_id=user_id)

    # Create guards
    code, resp = api_request('POST', 'templates?documentId=K7MN2P', template_doc(), user_id=None)
    assert_status("Templates: unauthenticated create denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P', template_doc(),
                             user_id='anon_1', sign_in_provider='anonymous')
    assert_status("Templates: anonymous create denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=k7mn2p', template_doc('k7mn2p'), user_id='alice')
    assert_status("Templates: lowercase code denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2', template_doc('K7MN2'), user_id='alice')
    assert_status("Templates: 5-char code denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=2ABCDE', template_doc('2ABCDE'), user_id='alice')
    assert_status("Templates: leading-digit code denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MNL2', template_doc('K7MNL2'), user_id='alice')
    assert_status("Templates: excluded-L code denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P', template_doc('M9NP3Q'), user_id='alice')
    assert_status("Templates: doc.id != code denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(copyCount={'integerValue': '5'}), user_id='alice')
    assert_status("Templates: non-zero initial copyCount denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(hidden={'booleanValue': True}), user_id='alice')
    assert_status("Templates: initial hidden=true denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(coverUrl={'stringValue': 'https://evil.example.com/a.jpg'}), user_id='alice')
    assert_status("Templates: non-Anitabi coverUrl denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(email={'stringValue': 'alice@example.com'}), user_id='alice')
    assert_status("Templates: unknown extra field denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(title={'stringValue': 'x' * 301}), user_id='alice')
    assert_status("Templates: oversized title denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(description={'stringValue': 'x' * 501}), user_id='alice')
    assert_status("Templates: oversized description denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(routeJson={'stringValue': 'x' * 200001}), user_id='alice')
    assert_status("Templates: oversized routeJson denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P',
                             template_doc(placeCount={'integerValue': '0'}), user_id='alice')
    assert_status("Templates: placeCount==0 denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates?documentId=K7MN2P', template_doc(), user_id='alice')
    assert_status("Templates: valid author create succeeds (200)", 200, code, resp=resp)

    # Read & list queries
    code, resp = api_request('GET', 'templates/K7MN2P', user_id=None)
    assert_status("Templates: public get on non-hidden template succeeds (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'templates/ZZZZZ9', user_id=None)
    assert_status("Templates: public get on non-existent code returns 404 (not 403)", 404, code, resp=resp)

    code, resp = run_template_query('hidden', 'EQUAL', {'booleanValue': False}, user_id=None)
    assert_status("Templates: public list where hidden==false succeeds (200)", 200, code, resp=resp)

    code, resp = run_template_query(user_id=None)
    assert_status("Templates: unfiltered list denied (403)", 403, code, resp=resp)

    code, resp = run_template_query('hidden', 'EQUAL', {'booleanValue': True}, user_id='bob')
    assert_status("Templates: list where hidden==true denied (403)", 403, code, resp=resp)

    code, resp = run_template_query('authorId', 'EQUAL', {'stringValue': 'alice'}, user_id='bob')
    assert_status("Templates: listing another user's authorId denied (403)", 403, code, resp=resp)

    code, resp = run_template_query('authorId', 'EQUAL', {'stringValue': 'alice'}, user_id='alice')
    assert_status("Templates: author listing own authorId succeeds (200)", 200, code, resp=resp)

    # Author republish & immutable field protection (including FieldValue.delete() bypass)
    code, resp = api_request('PATCH', 'templates/K7MN2P',
                             template_doc(title={'stringValue': 'Uji Pilgrimage v2'},
                                          coverUrl={'stringValue': 'https://img-tc.anitabi.cn/points/42/sample.jpg'},
                                          updatedAt=ts(0.1)),
                             user_id='alice')
    assert_status("Templates: author republish update succeeds (200)", 200, code, resp=resp)

    code, resp = api_request('PATCH', 'templates/K7MN2P',
                             template_doc(title={'stringValue': 'Hacked'}, updatedAt=ts(0.2)),
                             user_id='bob')
    assert_status("Templates: non-author update denied (403)", 403, code, resp=resp)

    for protected in ['hidden', 'authorId', 'copyCount', 'createdAt']:
        code, resp = api_request('PATCH', f'templates/K7MN2P?updateMask.fieldPaths={protected}',
                                 {'fields': {}}, user_id='alice')
        assert_status(f"Templates: FieldValue.delete() on {protected} denied (403)", 403, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'hidden': {'booleanValue': True}, 'updatedAt': ts(0.2)}, 'alice')
    assert_status("Templates: author cannot flip hidden flag (403)", 403, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '99'}, 'updatedAt': ts(0.2)}, 'alice')
    assert_status("Templates: author cannot inflate copyCount in republish (403)", 403, code, resp=resp)

    # copyCount atomic +1
    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '1'}}, None)
    assert_status("Templates: unauthenticated copyCount +1 denied (403)", 403, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '1'}}, 'bob')
    assert_status("Templates: signed-in copyCount +1 succeeds (200)", 200, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '3'}}, 'bob')
    assert_status("Templates: copyCount +2 denied (403)", 403, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '0'}}, 'bob')
    assert_status("Templates: copyCount -1 denied (403)", 403, code, resp=resp)

    code, resp = patch('templates/K7MN2P',
                       {'copyCount': {'integerValue': '2'}, 'title': {'stringValue': 'Tampered'}}, 'bob')
    assert_status("Templates: copyCount +1 combined with title edit denied (403)", 403, code, resp=resp)

    # Reports
    def report_doc(tpl_code='K7MN2P', reporter='bob', reason='spam', note='Duplicate link'):
        fields = {
            'templateCode': {'stringValue': tpl_code},
            'reporterId': {'stringValue': reporter},
            'reason': {'stringValue': reason},
            'createdAt': ts(0),
        }
        if note is not None:
            fields['note'] = {'stringValue': note}
        return {'fields': fields}

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=bob', report_doc(), user_id='bob')
    assert_status("Template reports: non-author create succeeds (200)", 200, code, resp=resp)

    code, resp = api_request('PATCH', 'templates/K7MN2P/reports/bob',
                             report_doc(reason='inaccurate', note='Wrong pin'), user_id='bob')
    assert_status("Template reports: reporter update succeeds (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'templates/K7MN2P/reports/bob', user_id='bob')
    assert_status("Template reports: reporter can get own report (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'templates/K7MN2P/reports/bob', user_id='alice')
    assert_status("Template reports: author cannot read reporter's report (403)", 403, code, resp=resp)

    code, resp = api_request('POST', ':runQuery',
                             {'structuredQuery': {'from': [{'collectionId': 'reports'}]}}, user_id='bob')
    assert_status("Template reports: list reports denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=alice',
                             report_doc(reporter='alice'), user_id='alice')
    assert_status("Template reports: author self-report denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=carol',
                             report_doc(reporter='bob'), user_id='carol')
    assert_status("Template reports: spoofed reporterId denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=carol',
                             report_doc(tpl_code='OTHER9', reporter='carol'), user_id='carol')
    assert_status("Template reports: mismatched templateCode denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=carol',
                             report_doc(reporter='carol', reason='not_a_reason'), user_id='carol')
    assert_status("Template reports: invalid reason denied (403)", 403, code, resp=resp)

    code, resp = api_request('POST', 'templates/K7MN2P/reports?documentId=carol',
                             report_doc(reporter='carol', note='x' * 501), user_id='carol')
    assert_status("Template reports: oversized note denied (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'templates/K7MN2P/reports/bob', user_id='bob')
    assert_status("Template reports: delete denied (403)", 403, code, resp=resp)

    # Admin moderation (hidden=true) & author delete
    code, resp = api_request('PATCH', 'templates/K7MN2P?updateMask.fieldPaths=hidden',
                             {'fields': {'hidden': {'booleanValue': True}}}, admin=True)
    assert_status("Templates setup: admin hides template (200)", 200, code, resp=resp)

    code, resp = api_request('GET', 'templates/K7MN2P', user_id=None)
    assert_status("Templates: public get on hidden template denied (403)", 403, code, resp=resp)

    code, resp = api_request('GET', 'templates/K7MN2P', user_id='bob')
    assert_status("Templates: other user get on hidden template denied (403)", 403, code, resp=resp)

    code, resp = api_request('GET', 'templates/K7MN2P', user_id='alice')
    assert_status("Templates: author can still get own hidden template (200)", 200, code, resp=resp)

    code, resp = patch('templates/K7MN2P', {'copyCount': {'integerValue': '2'}}, 'bob')
    assert_status("Templates: copyCount +1 on hidden template denied (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'templates/K7MN2P', user_id='bob')
    assert_status("Templates: non-author delete denied (403)", 403, code, resp=resp)

    code, resp = api_request('DELETE', 'templates/K7MN2P', user_id='alice')
    assert_status("Templates: author can delete own hidden template (200)", 200, code, resp=resp)

    print(f"\nALL {tests_passed}/{tests_total} FIRESTORE RULES TESTS PASSED!")

if __name__ == '__main__':
    main()
