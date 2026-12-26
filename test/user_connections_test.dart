import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monumento/application/profile/follow/follow_bloc.dart';
import 'package:monumento/data/models/user_model.dart';
import 'package:monumento/domain/entities/user_entity.dart';
import 'package:monumento/domain/repositories/social_repository.dart';
import 'package:monumento/presentation/profile_screen/mobile/user_connections_screen.dart';
import 'package:monumento/service_locator.dart';

class _Repository extends Fake implements SocialRepository {
  final requests = <String>[];
  final profile = Completer<UserModel>();
  final status = Completer<({String viewerUid, bool following})>();

  @override
  Future<UserModel> getUserByUid({required String uid}) {
    requests.add(uid);
    if (requests.length == 1) return Future.error(Exception('offline'));
    return profile.future;
  }

  @override
  Future<({String viewerUid, bool following})> getFollowStatus({
    required UserEntity targetUser,
  }) =>
      status.future;
}

void main() {
  const target = UserEntity(
    uid: 'target',
    email: 'target@example.org',
    username: 'target',
    profilePictureUrl: null,
    followers: ['old'],
  );

  testWidgets('reloads the viewed profile before showing either list', (
    tester,
  ) async {
    final repository = _Repository();
    locator.registerSingleton<SocialRepository>(repository);
    addTearDown(() => locator.unregister<SocialRepository>());

    await tester.pumpWidget(
      const MaterialApp(home: UserConnectionsScreen(index: 0, profile: target)),
    );
    await tester.pumpAndSettle();
    expect(repository.requests, ['target']);
    await tester.tap(find.text('Could not load profile. Retry'));
    await tester.pump();
    expect(repository.requests, ['target', 'target']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TabBarView), findsNothing);
  });

  test('a delayed status identifies both the viewer and the target', () async {
    final repository = _Repository();
    final bloc = FollowBloc(repository);
    addTearDown(bloc.close);
    final result = bloc.stream.firstWhere((s) => s is FollowStatusRetrieved);
    bloc.add(const GetFollowStatus(targetUser: target));
    await bloc.stream.firstWhere((s) => s is LoadingFollowState);
    repository.status.complete((viewerUid: 'alice', following: true));
    final state = await result;
    expect(
      state,
      const FollowStatusRetrieved(
        viewerUid: 'alice',
        targetUid: 'target',
        following: true,
      ),
    );
    expect(
      state,
      isNot(
        const FollowStatusRetrieved(
          viewerUid: 'bob',
          targetUid: 'target',
          following: true,
        ),
      ),
    );
  });
}
