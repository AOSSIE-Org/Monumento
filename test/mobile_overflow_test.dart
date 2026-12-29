import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monumento/application/authentication/authentication_bloc.dart';
import 'package:monumento/application/authentication/login_register/login_register_bloc.dart';
import 'package:monumento/application/discover/discover_profile/discover_profile_bloc.dart';
import 'package:monumento/application/popular_monuments/bookmark_monuments/bookmark_monuments_bloc.dart';
import 'package:monumento/application/popular_monuments/popular_monuments_bloc.dart';
import 'package:monumento/application/profile/follow/follow_bloc.dart';
import 'package:monumento/application/profile/profile_posts/profile_posts_bloc.dart';
import 'package:monumento/domain/entities/monument_entity.dart';
import 'package:monumento/domain/entities/user_entity.dart';
import 'package:monumento/domain/repositories/authentication_repository.dart';
import 'package:monumento/domain/repositories/monument_repository.dart';
import 'package:monumento/domain/repositories/social_repository.dart';
import 'package:monumento/presentation/authentication/mobile/login_view_mobile.dart';
import 'package:monumento/presentation/authentication/mobile/onboarding_view_mobile.dart';
import 'package:monumento/presentation/authentication/mobile/reset_password_view_mobile.dart';
import 'package:monumento/presentation/authentication/mobile/sign_up_view_mobile.dart';
import 'package:monumento/presentation/discover/mobile/discover_profile_view_mobile.dart';
import 'package:monumento/presentation/discover/mobile/widgets/discover_generic_grid_section.dart';
import 'package:monumento/presentation/discover/mobile/widgets/discover_section_header_widget.dart';
import 'package:monumento/presentation/profile_screen/mobile/profile_screen_mobile.dart';
import 'package:monumento/service_locator.dart';

class _FakeAuthRepo extends Fake implements AuthenticationRepository {}

class _FakeSocialRepo extends Fake implements SocialRepository {}

class _FakeMonumentRepo extends Fake implements MonumentRepository {}

class _StubAuthenticationBloc extends AuthenticationBloc {
  _StubAuthenticationBloc(AuthenticationState initialState)
      : super(_FakeAuthRepo()) {
    // ignore: invalid_use_of_visible_for_testing_member
    emit(initialState);
  }
}

class _StubProfilePostsBloc extends ProfilePostsBloc {
  _StubProfilePostsBloc() : super(_FakeSocialRepo());

  @override
  void add(ProfilePostsEvent event) {}
}

class _StubBookmarkMonumentsBloc extends BookmarkMonumentsBloc {
  _StubBookmarkMonumentsBloc() : super(_FakeMonumentRepo());

  @override
  void add(BookmarkMonumentsEvent event) {}
}

class _StubDiscoverProfileBloc extends DiscoverProfileBloc {
  _StubDiscoverProfileBloc() : super(_FakeSocialRepo());

  @override
  void add(DiscoverProfileEvent event) {}
}

class _StubPopularMonumentsBloc extends PopularMonumentsBloc {
  _StubPopularMonumentsBloc() : super(_FakeMonumentRepo());

  @override
  void add(PopularMonumentsEvent event) {}
}

Widget _wrapForMobileTest(
  Widget child, {
  Size size = const Size(320, 568),
  double textScale = 1.2,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (context, _) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child,
        ),
      );
    },
  );
}

void main() {
  const testUser = UserEntity(
    uid: 'u1',
    email: 'test@example.com',
    name: 'Test Monumento User With Long Name',
    profilePictureUrl: null,
    status: 'Exploring world monuments and heritage sites',
    username: 'test_monumento_user',
    posts: ['p1', 'p2', 'p3', 'p4'],
    followers: ['f1', 'f2', 'f3', 'f4', 'f5'],
    following: ['g1', 'g2', 'g3'],
  );

  setUp(() async {
    await locator.reset();
    final authBloc = _StubAuthenticationBloc(const Authenticated(testUser));
    locator.registerSingleton<AuthenticationBloc>(authBloc);
    locator.registerSingleton<LoginRegisterBloc>(
      LoginRegisterBloc(_FakeAuthRepo(), _FakeSocialRepo(), authBloc),
    );
    locator.registerSingleton<ProfilePostsBloc>(_StubProfilePostsBloc());
    locator.registerSingleton<BookmarkMonumentsBloc>(
      _StubBookmarkMonumentsBloc(),
    );
    locator.registerSingleton<DiscoverProfileBloc>(_StubDiscoverProfileBloc());
    locator.registerSingleton<FollowBloc>(FollowBloc(_FakeSocialRepo()));
    locator
        .registerSingleton<PopularMonumentsBloc>(_StubPopularMonumentsBloc());
  });

  tearDown(() async {
    await locator.reset();
  });

  testWidgets('LoginViewMobile does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapForMobileTest(const LoginViewMobile()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('SignUpViewMobile does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapForMobileTest(const SignUpViewMobile()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'ResetPasswordViewMobile does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester
        .pumpWidget(_wrapForMobileTest(const ResetPasswordViewMobile()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'OnboardingViewMobile does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapForMobileTest(const OnboardingViewMobile()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'ProfileScreenMobile header does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapForMobileTest(const ProfileScreenMobile()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'DiscoverProfileViewMobile does not overflow on 320x568 with 1.2x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapForMobileTest(const DiscoverProfileViewMobile(user: testUser)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Discover section header and grid items do not overflow on 320x568',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const monument = MonumentEntity(
      id: 'm1',
      name: 'Very Long Monument Name That Wraps Two Lines',
      city: 'Agra',
      country: 'India',
      imageUrl: '',
      image_1x1_: '',
      wiki: '',
      wikiPageId: '1',
      rating: 4.9,
      coordinates: [27.1751, 78.0421],
    );

    await tester.pumpWidget(
      _wrapForMobileTest(
        Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                DiscoverSectionHeaderWidget(
                  title: 'Popular Monuments Around The World',
                  onSeeAllTap: () {},
                ),
                GenericGridSection<MonumentEntity>(
                  items: const [monument],
                  itemWidth: 68.w,
                  itemHeight: 112.h,
                  itemBuilder: (item) => GenericGridItemWidget<MonumentEntity>(
                    item: item,
                    getTitle: (m) => m.name,
                    getImage: (m) => m.imageUrl,
                    onTapBuilder: (_) => () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
