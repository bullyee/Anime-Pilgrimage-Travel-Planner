import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/auth/screens/login_screen.dart';
import 'package:trip_planner/features/sharing/invite_links.dart';
import 'package:trip_planner/features/sharing/models/trip_invite.dart';
import 'package:trip_planner/features/sharing/models/trip_member.dart';
import 'package:trip_planner/features/sharing/providers/group_sharing_providers.dart';
import 'package:trip_planner/features/sharing/screens/join_trip_screen.dart';
import 'package:trip_planner/features/sharing/services/group_sharing_service.dart';
import 'package:trip_planner/features/sharing/sharing_text.dart';
import 'package:trip_planner/features/sharing/web_join_help.dart';
import 'package:trip_planner/features/sharing/widgets/invite_sheet.dart';
import 'package:trip_planner/features/trip/screens/trip_members_tab.dart';
import 'package:trip_planner/features/trip/screens/trip_screen.dart';
import 'package:trip_planner/features/trip/widgets/trip_card.dart';
import 'package:trip_planner/l10n/app_localizations.dart';

import 'fake_sharing_firestore.dart';
import 'package:trip_planner/features/sharing/widgets/signed_out_trip_notice.dart';

const _token = '8f3c41d2-5b6e-4a7f-9c0d-1e2f3a4b5c6d';

TripInvite _invite({
  TripMemberRole role = TripMemberRole.editor,
  bool revoked = false,
  Duration expiresIn = const Duration(days: 7),
}) =>
    TripInvite(
      token: _token,
      shortCode: 'K7MQ2P',
      tripId: 't1',
      role: role,
      createdBy: 'aki',
      inviterName: 'Aki',
      tripTitle: 'Kansai with friends',
      tripDates: '2026-11-20',
      stopCount: 12,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(expiresIn),
      isRevoked: revoked,
    );

TripMember _member(String id, String name, TripMemberRole role, {int minutes = 0}) => TripMember(
      userId: id,
      tripId: 't1',
      role: role,
      displayName: name,
      joinedAt: DateTime(2026, 11, 1).add(Duration(minutes: minutes)),
    );

/// The sharing backend without Firestore: canned members, invites and
/// previews, and a log of what the screens asked it to do.
class _FakeSharing extends GroupSharingService {
  _FakeSharing(this.db, {String userId = 'u1'})
      : super(firestore: FakeSharingFirestore(), db: db, currentUserId: userId);

  final AppDatabase db;
  final calls = <String>[];
  List<TripMember> members = [];
  List<TripInvite> invites = [];
  TripInvite? preview;
  Object? previewError;

  /// Who owned the trip when its invite was made.
  String? ownerAtCreate;

  @override
  Future<TripInvite> createInvite({
    required String tripId,
    required TripMemberRole role,
    String? inviterName,
    String? inviterAvatarUrl,
    List<String>? emailAllowlist,
  }) async {
    calls.add('create ${role.name} as $inviterName');
    ownerAtCreate = (await (db.select(db.trips)..where((t) => t.id.equals(tripId))).getSingleOrNull())?.ownerId;
    return _invite(role: role);
  }

  @override
  Stream<List<TripMember>> watchTripMembers(String tripId) => Stream.value(members);

  @override
  Stream<List<TripInvite>> watchTripInvites(String tripId) => Stream.value(invites);

  @override
  Future<void> updateMemberRole(String tripId, String memberUserId, TripMemberRole newRole) async =>
      calls.add('role $memberUserId ${newRole.name}');

  @override
  Future<void> removeMember(String tripId, String memberUserId) async => calls.add('remove $memberUserId');

  @override
  Future<void> transferOwnership(String tripId, String newOwnerId) async => calls.add('owner $newOwnerId');

  @override
  Future<void> revokeInvite(String token) async => calls.add('stop $token');

  @override
  Future<void> unshareTrip(String tripId) async => calls.add('unshare $tripId');

  @override
  Future<void> leaveTrip(String tripId) async => calls.add('leave $tripId');

  @override
  Future<TripInvite?> getInvitePreview(String tokenOrCode) async {
    calls.add('preview $tokenOrCode');
    if (previewError case final error?) throw error;
    return preview;
  }

  /// Joins, then brings the trip down the way the sync engine would.
  @override
  Future<TripMember> joinTripWithInvite(
    String tokenOrCode, {
    String? displayName,
    String? avatarUrl,
    String? userEmail,
  }) async {
    calls.add('join $tokenOrCode as $displayName (${userEmail ?? 'no-email'})');
    final invite = preview!;
    await db.into(db.trips).insert(TripsCompanion.insert(
          id: invite.tripId,
          title: invite.tripTitle,
          ownerId: 'aki',
          sharing: const Value('group'),
        ));
    members = [
      ...members,
      _member(super.currentUserId, displayName ?? '', invite.role),
    ];
    return TripMember(
      userId: super.currentUserId,
      tripId: invite.tripId,
      role: invite.role,
      displayName: displayName ?? '',
      joinedAt: DateTime.now(),
    );
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController({required this.uidProvider, required this.onSignIn});

  final StateProvider<String> uidProvider;
  final Future<void> Function(void Function(String uid) setUid) onSignIn;

  @override
  AsyncValue<User?> build() => const AsyncData(null);

  @override
  Future<void> signInWithGoogle({
    Duration? desktopTimeout,
    DesktopAuthConsentRunner? consentRunner,
    String? testDesktopClientId,
    String? testDesktopClientSecret,
    BrowserLauncher? testBrowserLauncher,
  }) =>
      onSignIn((uid) => ref.read(uidProvider.notifier).state = uid);
}

void main() {
  late AppDatabase db;
  late _FakeSharing sharing;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sharing = _FakeSharing(db);
  });

  tearDown(() => db.close());

  Future<Trip> addTrip({String ownerId = 'u1', String sharingMode = 'private'}) async {
    await db.into(db.trips).insert(TripsCompanion.insert(
          id: 't1',
          title: 'Uji day trip',
          ownerId: ownerId,
          sharing: Value(sharingMode),
          startDate: const Value('2026-11-20'),
        ));
    return (db.select(db.trips)..where((t) => t.id.equals('t1'))).getSingle();
  }

  Future<void> pump(
    WidgetTester tester,
    RouterConfig<Object> router, {
    String userId = 'u1',
    String? userEmail = 'bea@example.com',
    WebJoinBrowser? browser,
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue(userId),
        groupSharingServiceProvider.overrideWithValue(sharing),
        sharingProfileProvider.overrideWithValue((name: 'Bea', avatarUrl: null, email: userEmail)),
        webJoinBrowserProvider.overrideWithValue(browser),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  GoRouter membersRouter(Trip trip) => GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => Scaffold(body: TripMembersTab(trip: trip))),
      ]);

  /// Lets drift close its streams before the test ends.
  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  group('Members tab', () {
    testWidgets('a private trip says what sharing sends, and its invite sheet makes an invite', (tester) async {
      final trip = await addTrip();
      await pump(tester, membersRouter(trip));

      expect(find.text('Plan this trip together'), findsOneWidget);
      expect(find.text('Shared with the trip'), findsOneWidget);
      expect(find.text('Only you'), findsOneWidget);

      await tester.tap(find.text('Invite people'));
      await tester.pumpAndSettle();
      expect(find.text('Invite to Uji day trip'), findsOneWidget);
      expect(find.textContaining("This is the trip's first invite"), findsOneWidget);

      await tester.tap(find.text('View only'));
      await tester.tap(find.text('Create invite'));
      await tester.pumpAndSettle();

      expect(sharing.calls, contains('create viewer as Bea'));
      expect(find.byWidgetPredicate((w) => w is SelectableText && w.data == 'K7M Q2P'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text('Can view'), findsOneWidget);

      await tester.tap(find.text('Stop this invite'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('stop $_token'));
      expect(find.text('Invite to Uji day trip'), findsNothing);
      await done(tester);
    });

    testWidgets('a trip made before signing in becomes yours before its first invite', (tester) async {
      final trip = await addTrip(ownerId: guestUserId);
      await pump(tester, membersRouter(trip));

      await tester.tap(find.text('Invite people'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create invite'));
      await tester.pumpAndSettle();

      expect(sharing.calls, anyElement(startsWith('create ')));
      expect(sharing.ownerAtCreate, 'u1');
      await done(tester);
    });

    testWidgets("someone else's private copy has nothing to invite to", (tester) async {
      final trip = await addTrip(ownerId: 'aki');
      await pump(tester, membersRouter(trip));

      expect(find.text('Plan this trip together'), findsOneWidget);
      expect(find.text('Invite people'), findsNothing);
      await done(tester);
    });

    testWidgets('the owner sees who is in the trip and can change what each can do', (tester) async {
      final trip = await addTrip(sharingMode: 'group');
      sharing
        ..members = [
          _member('ren', 'Ren', TripMemberRole.viewer, minutes: 2),
          _member('u1', 'Bea', TripMemberRole.owner),
          _member('aki', 'Aki', TripMemberRole.editor, minutes: 1),
        ]
        ..invites = [_invite()];
      await pump(tester, membersRouter(trip));

      expect(find.text('3 people'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Owner'), findsOneWidget);
      expect(find.text('Can view'), findsOneWidget);
      expect(find.text('K7M Q2P'), findsOneWidget);
      // The owner first, then by when they joined.
      final names = tester.widgetList<Text>(find.descendant(of: find.byType(ListTile), matching: find.byType(Text)));
      expect(names.map((t) => t.data).where(['You', 'Aki', 'Ren'].contains), ['You', 'Aki', 'Ren']);

      await tester.tap(find.byTooltip('Change what Aki can do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make view only'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('role aki viewer'));

      await tester.tap(find.byTooltip('Change what Ren can do'));
      await tester.pumpAndSettle();
      expect(find.text('Allow editing'), findsOneWidget);
      await tester.tap(find.text('Remove from trip'));
      await tester.pumpAndSettle();
      expect(find.text('Remove Ren from the trip?'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('remove ren'));

      await tester.tap(find.byTooltip('Change what Aki can do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make owner'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Make owner'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('owner aki'));

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('stop $_token'));

      expect(find.text('Aki and Ren keep their own copy of the trip, as it is then. It just stops syncing.'),
          findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Stop sharing'));
      await tester.pumpAndSettle();
      expect(find.text('Stop sharing Uji day trip?'), findsOneWidget);
      expect(find.text('Leave trip'), findsNothing, reason: 'the owner stops sharing instead');
      await tester.tap(find.widgetWithText(FilledButton, 'Stop sharing'));
      await tester.pumpAndSettle();
      expect(sharing.calls, containsAllInOrder(['stop $_token', 'unshare t1']));
      await done(tester);
    });

    testWidgets('a member who is not the owner can leave, after saying so', (tester) async {
      final trip = await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.editor, minutes: 1),
      ];
      await pump(tester, membersRouter(trip));

      expect(find.text('Stop sharing'), findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Leave trip'));
      await tester.pumpAndSettle();
      expect(find.text('Leave Uji day trip?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(sharing.calls, isNot(contains('leave t1')));

      await tester.tap(find.widgetWithText(OutlinedButton, 'Leave trip'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
      await tester.pumpAndSettle();
      expect(sharing.calls, contains('leave t1'));
      expect(find.text('You left Uji day trip. Your copy is still here.'), findsOneWidget);
      await done(tester);
    });

    testWidgets("a viewer sees who is in the trip but can't change it", (tester) async {
      final trip = await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.viewer, minutes: 1),
      ];
      await pump(tester, membersRouter(trip));

      expect(find.text('2 people'), findsOneWidget);
      expect(find.text('Aki'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.byTooltip('Change what Aki can do'), findsNothing);
      expect(find.text('Invite'), findsNothing);
      expect(find.text('Stop sharing'), findsNothing);
      await done(tester);
    });
  });

  testWidgets("the trip page's invite button opens the invite sheet for the owner", (tester) async {
    await addTrip();
    await pump(
      tester,
      GoRouter(initialLocation: '/trips/t1', routes: [
        GoRoute(path: '/trips/:tripId', builder: (_, s) => TripScreen(tripId: s.pathParameters['tripId']!)),
      ]),
    );

    await tester.tap(find.byTooltip('Invite people'));
    await tester.pumpAndSettle();

    expect(find.text('Invite to Uji day trip'), findsOneWidget);
    await done(tester);
  });

  group('Trip page by role', () {
    GoRouter tripRouter() => GoRouter(initialLocation: '/trips/t1', routes: [
          GoRoute(path: '/trips/:tripId', builder: (_, s) => TripScreen(tripId: s.pathParameters['tripId']!)),
        ]);

    final dayMenus = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('dayMenu-'));

    Future<List<String>> menuItems(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('tripMenu')));
      await tester.pumpAndSettle();
      final items = tester
          .widgetList<PopupMenuItem<String>>(find.byWidgetPredicate((w) => w is PopupMenuItem<String>))
          .map((i) => i.value!)
          .toList();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      return items;
    }

    testWidgets('a viewer can look but not change the trip, and can leave it', (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.viewer, minutes: 1),
      ];
      await pump(tester, tripRouter());

      expect(find.textContaining('View only'), findsOneWidget);
      expect(find.byTooltip('Invite people'), findsNothing);
      // export_example is the developer's (debug builds, as tests are).
      expect(await menuItems(tester), ['publish_template', 'export_gpx', 'export_geojson', 'export_example', 'trash', 'leave']);

      // The Places tab, with nothing to change.
      expect(find.byKey(const Key('addPlaces')), findsNothing);
      expect(find.byKey(const Key('newDayButton')), findsNothing);
      expect(dayMenus, findsNothing);
      await done(tester);
    });

    testWidgets('an editor can change the trip and leave it, but not delete it for everyone', (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.editor, minutes: 1),
      ];
      await pump(tester, tripRouter());

      expect(find.textContaining('View only'), findsNothing);
      expect(await menuItems(tester), ['edit', 'publish_template', 'export_gpx', 'export_geojson', 'export_example', 'trash', 'leave']);
      expect(find.byKey(const Key('addPlaces')), findsOneWidget);
      expect(find.byKey(const Key('newDayButton')), findsOneWidget);
      await done(tester);
    });

    testWidgets("while your role is unknown, someone else's shared trip can't be changed", (tester) async {
      // Your own member record hasn't come down yet (or couldn't load), so a
      // viewer can't be told from an editor: no edit controls until it does.
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [_member('aki', 'Aki', TripMemberRole.owner)];
      await pump(tester, tripRouter());

      expect(find.textContaining('View only'), findsNothing, reason: "it isn't known to be view only either");
      expect(find.byKey(const Key('tripMenu')), findsNothing);
      expect(find.byKey(const Key('addPlaces')), findsNothing);
      expect(dayMenus, findsNothing);
      await done(tester);
    });

    testWidgets('signed out, a shared trip still here says so, and Members asks to sign in', (tester) async {
      // Signing out leaves the trip on the device, but its members are in
      // Firestore, which only a signed-in member can read.
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [_member('aki', 'Aki', TripMemberRole.owner)];
      await pump(tester, tripRouter(), userId: guestUserId);

      expect(find.byKey(const Key('signedOutTripStrip')), findsOneWidget);
      expect(find.text(signedOutTripText), findsOneWidget);

      await tester.tap(find.text('Members'));
      await tester.pumpAndSettle();
      expect(find.textContaining("Couldn't load who's in this trip"), findsNothing);
      expect(find.text(signedOutTripText), findsNWidgets(2));
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
      await done(tester);
    });

    testWidgets('signed in, a shared trip has no signed-out strip', (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.members = [_member('aki', 'Aki', TripMemberRole.owner), _member('u1', 'Bea', TripMemberRole.editor, minutes: 1)];
      await pump(tester, tripRouter());

      expect(find.byKey(const Key('signedOutTripStrip')), findsNothing);
      await done(tester);
    });

    testWidgets('the owner can edit and delete the trip', (tester) async {
      await addTrip();
      await pump(tester, tripRouter());

      expect(await menuItems(tester), ['edit', 'publish_template', 'export_gpx', 'export_geojson', 'export_example', 'trash', 'delete']);
      await done(tester);
    });
  });

  group('Members on trip cards', () {
    test('the line names up to two others, then counts them', () {
      expect(membersLine([]), 'Only you so far');
      expect(membersLine(['Aki']), 'You and Aki');
      expect(membersLine(['Aki', 'Ren']), 'You, Aki and Ren');
      expect(membersLine(['Aki', 'Ren', 'Sora']), 'You and 3 others');
    });

    testWidgets("a shared trip's card shows the others, the owner first", (tester) async {
      await addTrip(sharingMode: 'group');
      sharing.members = [
        _member('ren', 'Ren', TripMemberRole.viewer, minutes: 2),
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.editor, minutes: 1),
      ];
      await pump(
        tester,
        GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold(body: TripMembersLine(tripId: 't1')))]),
      );

      expect(find.text('You, Aki and Ren'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('R'), findsOneWidget);
      expect(find.text('B'), findsNothing, reason: 'your own face is left out');
      await done(tester);
    });

    testWidgets('without your own member record yet, it just says shared', (tester) async {
      await addTrip(sharingMode: 'group');
      await pump(
        tester,
        GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold(body: TripMembersLine(tripId: 't1')))]),
      );

      expect(find.text('Shared'), findsOneWidget);
      await done(tester);
    });
  });

  group('Join screen', () {
    GoRouter joinRouter(String location) => GoRouter(initialLocation: location, routes: [
          GoRoute(path: '/join', builder: (_, s) => JoinTripScreen(invite: inviteFromQuery(s.uri.queryParameters))),
          GoRoute(path: '/trips', builder: (_, _) => const Scaffold(body: Text('my trips'))),
          GoRoute(path: '/trips/:tripId', builder: (_, s) => Scaffold(body: Text('trip ${s.pathParameters['tripId']}'))),
        ]);

    testWidgets('a code finds the trip, and joining opens it once it has come down', (tester) async {
      sharing.preview = _invite();
      await pump(tester, joinRouter('/join'));
      expect(find.text('Join a trip'), findsOneWidget);
      expect(find.text('Enter the code from your invite.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'k7mq2p');
      await tester.pumpAndSettle();

      expect(sharing.calls, contains('preview K7MQ2P'));
      expect(find.text('Aki invited you to edit'), findsOneWidget);
      expect(find.text('Kansai with friends'), findsOneWidget);
      expect(find.textContaining('12 stops'), findsOneWidget);

      await tester.tap(find.text('Join trip'));
      await tester.pumpAndSettle();

      expect(sharing.calls, contains('join $_token as Bea (bea@example.com)'));
      expect(find.text('trip t1'), findsOneWidget);
      await done(tester);
    });

    testWidgets('a pasted link opens its invite', (tester) async {
      sharing.preview = _invite();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') return {'text': inviteShareText(_invite())};
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pump(tester, joinRouter('/join'));

      await tester.tap(find.text('Paste an invite link'));
      await tester.pumpAndSettle();

      expect(sharing.calls, contains('preview $_token'));
      expect(find.text('Aki invited you to edit'), findsOneWidget);
      await done(tester);
    });

    testWidgets('an expired invite says so, and offers another code', (tester) async {
      sharing.preview = _invite(expiresIn: const Duration(days: -1));
      await pump(tester, joinRouter('/join?token=$_token'));

      expect(find.text('This invite has expired'), findsOneWidget);
      expect(find.text('Invites work for 7 days. Ask Aki for a new one.'), findsOneWidget);

      await tester.tap(find.text('Enter another code'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the code from your invite.'), findsOneWidget);
      await done(tester);
    });

    testWidgets('a stopped invite says someone stopped it', (tester) async {
      sharing.preview = _invite(revoked: true);
      await pump(tester, joinRouter('/join?token=$_token'));

      expect(find.text('This invite was stopped'), findsOneWidget);
      await done(tester);
    });

    testWidgets("an invite to a trip you're already in opens it", (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing
        ..preview = _invite()
        ..members = [_member('aki', 'Aki', TripMemberRole.owner), _member('u1', 'Bea', TripMemberRole.editor)];
      await pump(tester, joinRouter('/join?token=$_token'));

      expect(find.text("You're already in this trip"), findsOneWidget);
      await tester.tap(find.text('Open trip'));
      await tester.pumpAndSettle();
      expect(find.text('trip t1'), findsOneWidget);
      expect(sharing.calls.where((c) => c.startsWith('join')), isEmpty);
      await done(tester);
    });

    testWidgets('a different signed-in account seeing another account\'s leftover local trip can still join',
        (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing
        ..preview = _invite()
        ..members = [_member('aki', 'Aki', TripMemberRole.owner)];
      await pump(tester, joinRouter('/join?token=$_token'), userId: 'u2', userEmail: 'u2@example.com');

      expect(find.text("You're already in this trip"), findsNothing);
      expect(find.text('Join trip'), findsOneWidget);
      await done(tester);
    });

    testWidgets('hides Join trip while tripMembersProvider is still loading for an existing non-owner member',
        (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.preview = _invite();
      final membersController = StreamController<List<TripMember>>();
      addTearDown(membersController.close);

      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentUserIdProvider.overrideWithValue('u1'),
          groupSharingServiceProvider.overrideWithValue(sharing),
          sharingProfileProvider.overrideWithValue((name: 'Bea', avatarUrl: null, email: 'bea@example.com')),
          tripMembersProvider('t1').overrideWith((_) => membersController.stream),
        ],
        child: MaterialApp.router(routerConfig: joinRouter('/join?token=$_token')),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Checking membership…'), findsOneWidget);
      expect(find.text('Join trip'), findsNothing);

      membersController.add([
        _member('aki', 'Aki', TripMemberRole.owner),
        _member('u1', 'Bea', TripMemberRole.editor),
      ]);
      await tester.pumpAndSettle();

      expect(find.text("You're already in this trip"), findsOneWidget);
      expect(find.text('Join trip'), findsNothing);
      await done(tester);
    });

    testWidgets('falls through from Checking membership to Join trip if loading members errors', (tester) async {
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.preview = _invite();
      final membersController = StreamController<List<TripMember>>();
      addTearDown(membersController.close);

      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentUserIdProvider.overrideWithValue('u2'),
          groupSharingServiceProvider.overrideWithValue(sharing),
          sharingProfileProvider.overrideWithValue((name: 'U2', avatarUrl: null, email: 'u2@example.com')),
          tripMembersProvider('t1').overrideWith((_) => membersController.stream),
        ],
        child: MaterialApp.router(routerConfig: joinRouter('/join?token=$_token')),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Checking membership…'), findsOneWidget);
      expect(find.text('Join trip'), findsNothing);

      membersController.addError(Exception('permission-denied'));
      await tester.pumpAndSettle();

      expect(find.text('Checking membership…'), findsNothing);
      expect(find.text('Join trip'), findsOneWidget);
      await done(tester);
    });

    testWidgets("signed out, a trip still here from before asks to sign in, not that you're in it", (tester) async {
      // Joined, then signed out: the trip stayed on the device, but whoever
      // signs in next may not be in it, and nothing syncs until someone does.
      await addTrip(ownerId: 'aki', sharingMode: 'group');
      sharing.preview = _invite();
      await pump(tester, joinRouter('/join?token=$_token'), userId: guestUserId);

      expect(find.text("You're already in this trip"), findsNothing);
      expect(find.text('Sign in to join Kansai with friends'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      await done(tester);
    });

    testWidgets('signed out, it asks to sign in before joining', (tester) async {
      sharing.preview = _invite();
      await pump(tester, joinRouter('/join?token=$_token'), userId: guestUserId);

      expect(find.text('Sign in to join Kansai with friends'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Join trip'), findsNothing);
      expect(find.text('Open in the app'), findsNothing);
      expect(find.text('Open this in Chrome or Safari'), findsNothing);
      await done(tester);
    });

    group('on the web', () {
      const androidChrome = WebJoinBrowser(android: true, inApp: false);
      const androidLine = WebJoinBrowser(android: true, inApp: true);
      const iPhoneInstagram = WebJoinBrowser(android: false, inApp: true);
      const iPhoneSafari = WebJoinBrowser(android: false, inApp: false);

      testWidgets('an Android browser offers the app and its APK next to signing in', (tester) async {
        sharing.preview = _invite();
        await pump(tester, joinRouter('/join?token=$_token'), userId: guestUserId, browser: androidChrome);

        expect(find.text('Have the Android app?'), findsOneWidget);
        expect(find.text('Open in the app'), findsOneWidget);
        expect(find.text('Get the APK'), findsOneWidget);
        expect(find.text('Sign in with Google'), findsOneWidget);
        expect(find.text('Open this in Chrome or Safari'), findsNothing);
        await done(tester);
      });

      testWidgets("an app's own browser says to open the link elsewhere, and copies it", (tester) async {
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
          return null;
        });
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
        sharing.preview = _invite();
        await pump(tester, joinRouter('/join?token=$_token'), userId: guestUserId, browser: iPhoneInstagram);

        expect(find.text('Open this in Chrome or Safari'), findsOneWidget);
        expect(find.text('Open in the app'), findsNothing);

        await tester.tap(find.text('Copy link'));
        await tester.pumpAndSettle();
        expect(copied, inviteLink(_token));
        expect(find.text('Link copied. Paste it in Chrome or Safari.'), findsOneWidget);
        await done(tester);
      });

      testWidgets('signed in, only the app is offered, above the preview', (tester) async {
        sharing.preview = _invite();
        await pump(tester, joinRouter('/join?token=$_token'), browser: androidLine);

        expect(find.text('Have the Android app?'), findsOneWidget);
        expect(find.text('Open this in Chrome or Safari'), findsNothing);
        expect(find.text('Join trip'), findsOneWidget);
        await done(tester);
      });

      testWidgets('Safari on an iPhone needs nothing extra', (tester) async {
        sharing.preview = _invite();
        await pump(tester, joinRouter('/join?token=$_token'), userId: guestUserId, browser: iPhoneSafari);

        expect(find.text('Sign in with Google'), findsOneWidget);
        expect(find.text('Have the Android app?'), findsNothing);
        expect(find.text('Open this in Chrome or Safari'), findsNothing);
        await done(tester);
      });

      testWidgets("an invite that can't be used offers nothing", (tester) async {
        sharing.preview = _invite(expiresIn: const Duration(days: -1));
        await pump(tester, joinRouter('/join?token=$_token'), browser: androidChrome);

        expect(find.text('This invite has expired'), findsOneWidget);
        expect(find.text('Open in the app'), findsNothing);
        await done(tester);
      });
    });

    testWidgets('offline, it says so, and trying again finds the trip', (tester) async {
      sharing.previewError = FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      await pump(tester, joinRouter('/join?token=$_token'));

      expect(find.text("You're offline"), findsOneWidget);

      sharing
        ..previewError = null
        ..preview = _invite();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Aki invited you to edit'), findsOneWidget);
      await done(tester);
    });

    testWidgets('a code nobody made says so under the field', (tester) async {
      await pump(tester, joinRouter('/join'));

      await tester.enterText(find.byType(TextField), 'ABC234');
      await tester.pumpAndSettle();

      expect(find.text('No invite matches this code or link. Check it and try again.'), findsOneWidget);
      await done(tester);
    });

    Future<List<_FakeSharing>> pumpDynamicAuth(
      WidgetTester tester,
      RouterConfig<Object> router, {
      required Future<void> Function(void Function(String uid) setUid) onSignIn,
      bool watchService = false,
    }) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final uidProvider = StateProvider<String>((ref) => guestUserId);
      final services = <_FakeSharing>[];
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentUserIdProvider.overrideWith((ref) => ref.watch(uidProvider)),
          groupSharingServiceProvider.overrideWith((ref) {
            final uid = ref.watch(uidProvider);
            final service = _FakeSharing(db, userId: uid)..preview = _invite();
            services.add(service);
            return service;
          }),
          sharingProfileProvider.overrideWithValue((name: 'Bea', avatarUrl: null, email: 'bea@example.com')),
          webJoinBrowserProvider.overrideWithValue(null),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(uidProvider: uidProvider, onSignIn: onSignIn),
          ),
        ],
        child: Consumer(
          builder: (context, ref, child) {
            if (watchService) ref.watch(groupSharingServiceProvider);
            return child!;
          },
          child: MaterialApp.router(routerConfig: router),
        ),
      ));
      await tester.pumpAndSettle();
      return services;
    }

    testWidgets('signing in from an invite link reveals the preview instead of sticking on Finding the trip',
        (tester) async {
      final services = await pumpDynamicAuth(
        tester,
        joinRouter('/join?token=$_token'),
        onSignIn: (setUid) async => setUid('u1'),
      );

      expect(find.text('Sign in to join Kansai with friends'), findsOneWidget);

      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();

      expect(find.text('Finding the trip…'), findsNothing);
      expect(find.text('Join trip'), findsOneWidget);

      await tester.tap(find.text('Join trip'));
      await tester.pumpAndSettle();

      expect(services.length, 2, reason: 'groupSharingServiceProvider rebuilt with authenticated UID on join');
      expect(services.last.currentUserId, 'u1');
      expect(services.last.calls, contains('join $_token as Bea (bea@example.com)'));
      expect(find.text('trip t1'), findsOneWidget);
      await done(tester);
    });

    testWidgets('signing in after entering a short code stays on the invite preview', (tester) async {
      final services = await pumpDynamicAuth(
        tester,
        joinRouter('/join'),
        watchService: true,
        onSignIn: (setUid) async => setUid('u1'),
      );

      await tester.enterText(find.byType(TextField), 'k7mq2p');
      await tester.pumpAndSettle();
      expect(find.text('Sign in to join Kansai with friends'), findsOneWidget);

      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();

      expect(services.length, 2, reason: 'groupSharingServiceProvider rebuilt immediately on auth transition');
      expect(find.text('Enter the code from your invite.'), findsNothing);
      expect(find.text('Finding the trip…'), findsNothing);
      expect(find.text('Aki invited you to edit'), findsOneWidget);
      expect(find.text('Join trip'), findsOneWidget);

      await tester.tap(find.text('Join trip'));
      await tester.pumpAndSettle();

      expect(services.last.currentUserId, 'u1');
      expect(services.last.calls, contains('join $_token as Bea (bea@example.com)'));
      expect(find.text('trip t1'), findsOneWidget);
      await done(tester);
    });

    testWidgets('guards against double-tap during sign-in and recovers after a sign-in error', (tester) async {
      var attempts = 0;
      Completer<void>? firstAttempt;
      await pumpDynamicAuth(
        tester,
        joinRouter('/join?token=$_token'),
        onSignIn: (setUid) async {
          attempts++;
          if (attempts == 1) {
            firstAttempt = Completer<void>();
            return firstAttempt!.future;
          }
          setUid('u1');
        },
      );

      await tester.tap(find.text('Sign in with Google'));
      await tester.pump();
      expect(attempts, 1);
      expect(find.text('Signing in…'), findsOneWidget);

      // Rapid second tap while sign-in is in flight is ignored.
      await tester.tap(find.text('Signing in…'));
      await tester.pump();
      expect(attempts, 1);

      firstAttempt!.completeError(Exception('popup closed'));
      await tester.pumpAndSettle();

      expect(find.textContaining("Couldn't sign in"), findsOneWidget);
      expect(find.text('Sign in to join Kansai with friends'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);

      // Re-enabled button succeeds on retry.
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Join trip'), findsOneWidget);
      await done(tester);
    });
  });

  group('Localization', () {
    const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    const ja = Locale('ja');

    Future<void> pumpLocalized(
      WidgetTester tester,
      Locale locale,
      Widget home, {
      String userId = 'u1',
      WebJoinBrowser? browser,
    }) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentUserIdProvider.overrideWithValue(userId),
          groupSharingServiceProvider.overrideWithValue(sharing),
          sharingProfileProvider.overrideWithValue((name: 'Bea', avatarUrl: null, email: 'bea@example.com')),
          webJoinBrowserProvider.overrideWithValue(browser),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ));
      await tester.pumpAndSettle();
    }

    for (final (locale, label) in [(zhHant, 'zh_Hant'), (ja, 'ja')]) {
      final l10n = lookupAppLocalizations(locale);

      testWidgets('JoinTripScreen entry, preview, expired, offline, and WebJoinHelp in $label', (tester) async {
        // Entry
        await pumpLocalized(tester, locale, const JoinTripScreen());
        expect(find.text(l10n.joinTripTitle), findsOneWidget);
        expect(find.text(l10n.joinTripEnterCodePrompt), findsOneWidget);
        expect(find.text(l10n.joinTripFindButton), findsOneWidget);
        expect(find.text(l10n.joinTripPasteLink), findsOneWidget);
        await done(tester);

        // Preview with WebJoinHelp
        sharing.preview = _invite();
        await pumpLocalized(
          tester,
          locale,
          const JoinTripScreen(invite: _token),
          userId: guestUserId,
          browser: const WebJoinBrowser(android: true, inApp: true),
        );
        expect(find.text(l10n.webJoinInAppTitle), findsOneWidget);
        expect(find.text(l10n.webJoinAndroidTitle), findsOneWidget);
        expect(find.text(l10n.joinTripSignInTitle('Kansai with friends')), findsOneWidget);
        expect(find.text(l10n.authSignInWithGoogle), findsOneWidget);
        await done(tester);

        // Signed-in preview
        await pumpLocalized(tester, locale, const JoinTripScreen(invite: _token));
        expect(find.text(l10n.joinTripInvitedToEdit('Aki')), findsOneWidget);
        expect(find.text(l10n.joinTripJoinButton), findsOneWidget);
        expect(find.text(l10n.joinTripNotNow), findsOneWidget);
        await done(tester);

        // Expired
        sharing.preview = _invite(expiresIn: const Duration(days: -1));
        await pumpLocalized(tester, locale, const JoinTripScreen(invite: _token));
        expect(find.text(l10n.joinTripExpiredTitle), findsOneWidget);
        expect(find.text(l10n.joinTripExpiredBody('Aki')), findsOneWidget);
        await done(tester);

        // Offline
        sharing
          ..preview = null
          ..previewError = FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
        await pumpLocalized(tester, locale, const JoinTripScreen(invite: _token));
        expect(find.text(l10n.joinTripOfflineTitle), findsOneWidget);
        expect(find.text(l10n.sharingTryAgain), findsOneWidget);
        await done(tester);
      });

      testWidgets('InviteSheet choose and ready states in $label', (tester) async {
        final trip = await addTrip();
        await pumpLocalized(tester, locale, Scaffold(body: InviteSheet(trip: trip)));
        expect(find.text(l10n.inviteSheetTitle('Uji day trip')), findsOneWidget);
        expect(find.text(l10n.inviteSheetRolePrompt), findsOneWidget);
        expect(find.text(l10n.inviteSheetCreateButton), findsOneWidget);
        await done(tester);

        await pumpLocalized(tester, locale, Scaffold(body: InviteSheet(trip: trip, invite: _invite())));
        expect(find.text(l10n.inviteSheetCodeLabel), findsOneWidget);
        expect(find.text(roleLabel(TripMemberRole.editor, l10n: l10n)), findsOneWidget);
        expect(find.text(l10n.inviteSheetShareButton), findsOneWidget);
        expect(find.text(l10n.inviteSheetStopButton), findsOneWidget);
        await done(tester);
      });

      testWidgets('SignedOutTripStrip and LoginScreen in $label', (tester) async {
        await pumpLocalized(tester, locale, const Scaffold(body: SignedOutTripStrip()), userId: guestUserId);
        expect(find.text(l10n.sharingSignedOutNotice), findsOneWidget);
        expect(find.text(l10n.settingsSignInButton), findsOneWidget);
        await done(tester);

        await pumpLocalized(tester, locale, const LoginScreen(), userId: guestUserId);
        expect(find.text(l10n.appTitle), findsOneWidget);
        expect(find.text(l10n.authTagline), findsOneWidget);
        expect(find.text(l10n.authSignInWithGoogle), findsOneWidget);
        await done(tester);
      });
    }
  });
}
