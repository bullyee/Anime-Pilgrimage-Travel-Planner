import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/sharing/invite_links.dart';
import 'package:trip_planner/features/sharing/models/trip_invite.dart';
import 'package:trip_planner/features/sharing/models/trip_member.dart';
import 'package:trip_planner/features/sharing/sharing_text.dart';
import 'package:trip_planner/l10n/app_localizations.dart';

void main() {
  const token = '8f3c41d2-5b6e-4a7f-9c0d-1e2f3a4b5c6d';

  test('an invite link carries the token, not the code', () {
    expect(inviteLink(token), 'https://trip-planner-2775c.web.app/join?token=$token');
  });

  test('a short code is shown in two halves', () {
    expect(formatShortCode('K7MQ2P'), 'K7M Q2P');
    expect(formatShortCode('K7M'), 'K7M');
  });

  test('short codes use the alphabet without 0, O, 1 and I', () {
    expect(isShortCode('K7MQ2P'), isTrue);
    expect(isShortCode('K7MQ2O'), isFalse);
    expect(isShortCode('K7MQ21'), isFalse);
    expect(isShortCode('k7mq2p'), isFalse);
    expect(isShortCode('K7MQ2'), isFalse);
  });

  group('a link query', () {
    test('prefers the token', () {
      expect(inviteFromQuery({'token': token, 'code': 'K7MQ2P'}), token);
    });

    test('falls back to the code, upper-cased', () {
      expect(inviteFromQuery({'code': 'k7mq2p'}), 'K7MQ2P');
    });

    test('ignores what is neither', () {
      expect(inviteFromQuery({'token': 'nope', 'code': 'TOOLONG'}), isNull);
      expect(inviteFromQuery({}), isNull);
    });
  });

  group('pasted text', () {
    test('finds the token in the shared message', () {
      final invite = TripInvite(
        token: token,
        shortCode: 'K7MQ2P',
        tripId: 't1',
        role: TripMemberRole.editor,
        createdBy: 'u1',
        inviterName: 'Bea',
        tripTitle: 'Uji day trip',
        stopCount: 3,
        createdAt: DateTime(2026, 11, 3),
        expiresAt: DateTime(2026, 11, 10),
      );
      final text = inviteShareText(invite);
      expect(text, contains('K7M Q2P'));
      expect(inviteFromText(text), token);
    });

    test('reads a link at the end of a sentence', () {
      expect(inviteFromText('Join here: https://trip-planner-2775c.web.app/join?token=$token.'), token);
    });

    test('reads codes in the path and from the other host', () {
      expect(inviteFromText('https://trip-planner-2775c.firebaseapp.com/join/K7MQ2P'), 'K7MQ2P');
      expect(inviteFromText('https://trip-planner-2775c.web.app/join/$token'), token);
      expect(inviteFromText('https://trip-planner-2775c.web.app/join?code=k7mq2p'), 'K7MQ2P');
    });

    test('takes a bare code with spaces or in lower case', () {
      expect(inviteFromText('k7m q2p'), 'K7MQ2P');
      expect(inviteFromText(' K7M-Q2P '), 'K7MQ2P');
      expect(inviteFromText(token), token);
    });

    test("ignores other sites' links and other text", () {
      expect(inviteFromText('https://example.com/join?token=$token'), isNull);
      expect(inviteFromText('https://trip-planner-2775c.web.app/library'), isNull);
      expect(inviteFromText('see you tomorrow'), isNull);
      expect(inviteFromText(''), isNull);
    });
  });

  group('localization helpers', () {
    final invite = TripInvite(
      token: token,
      shortCode: 'K7MQ2P',
      tripId: 't1',
      role: TripMemberRole.editor,
      createdBy: 'u1',
      inviterName: 'Bea',
      tripTitle: 'Uji day trip',
      stopCount: 3,
      createdAt: DateTime(2026, 11, 3),
      expiresAt: DateTime(2026, 11, 10),
    );

    test('inviteShareText localizes across all 4 locales and stays parseable', () {
      final cases = [
        (const Locale('en'), 'Join “Uji day trip”'),
        (const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), '加入「Uji day trip」'),
        (const Locale('zh'), '加入「Uji day trip」'),
        (const Locale('ja'), '「Uji day trip」に参加'),
      ];
      for (final (locale, snippet) in cases) {
        final l10n = lookupAppLocalizations(locale);
        final text = inviteShareText(invite, l10n: l10n);
        expect(text, contains(snippet), reason: 'locale=$locale');
        expect(text, contains('K7M Q2P'), reason: 'locale=$locale');
        expect(inviteFromText(text), token, reason: 'locale=$locale');
      }
    });

    test('roleLabel and sharingErrorText localize in zh_Hant and ja', () {
      final zhHant = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));
      expect(roleLabel(TripMemberRole.owner, l10n: zhHant), '擁有者');
      expect(roleLabel(TripMemberRole.editor, l10n: zhHant), '可編輯');
      expect(roleLabel(TripMemberRole.viewer, l10n: zhHant), '僅檢視');
      expect(
        sharingErrorText(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
          zhHant.sharingActionCreateInvite,
          l10n: zhHant,
        ),
        contains('離線'),
      );
      expect(
        sharingErrorText(TimeoutException('timeout'), zhHant.sharingActionStopInvite, l10n: zhHant),
        contains('伺服器沒有回應'),
      );
      expect(
        sharingErrorText(
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
          zhHant.sharingActionCreateInvite,
          l10n: zhHant,
        ),
        contains('沒有權限'),
      );

      final ja = lookupAppLocalizations(const Locale('ja'));
      expect(roleLabel(TripMemberRole.owner, l10n: ja), 'オーナー');
      expect(roleLabel(TripMemberRole.editor, l10n: ja), '編集可能');
      expect(roleLabel(TripMemberRole.viewer, l10n: ja), '閲覧のみ');
      expect(
        sharingErrorText(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
          ja.sharingActionCreateInvite,
          l10n: ja,
        ),
        contains('オフライン'),
      );
      expect(
        sharingErrorText(TimeoutException('timeout'), ja.sharingActionStopInvite, l10n: ja),
        contains('応答がありません'),
      );
      expect(
        sharingErrorText(
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
          ja.sharingActionCreateInvite,
          l10n: ja,
        ),
        contains('権限がありません'),
      );
    });
  });
}
