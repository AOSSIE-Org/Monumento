import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:monumento/application/authentication/authentication_bloc.dart';
import 'package:monumento/domain/entities/user_entity.dart';
import 'package:monumento/domain/repositories/social_repository.dart';
import 'package:monumento/presentation/profile_screen/mobile/followers_screen.dart';
import 'package:monumento/presentation/profile_screen/mobile/following_screen.dart';
import 'package:monumento/service_locator.dart';
import 'package:monumento/utils/app_colors.dart';
import 'package:monumento/utils/app_text_styles.dart';

class UserConnectionsScreen extends StatefulWidget {
  final int index;
  final UserEntity? profile;

  const UserConnectionsScreen({super.key, required this.index, this.profile});

  @override
  State<UserConnectionsScreen> createState() => _UserConnectionsScreenState();
}

class _UserConnectionsScreenState extends State<UserConnectionsScreen> {
  late Future<UserEntity>? _profile = _loadProfile();

  Future<UserEntity>? _loadProfile() {
    final profile = widget.profile;
    if (profile == null) return null;
    return locator<SocialRepository>()
        .getUserByUid(uid: profile.uid)
        .then((user) => user.toEntity());
  }

  @override
  void didUpdateWidget(UserConnectionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile?.uid != widget.profile?.uid) {
      _profile = _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_profile != null) {
      return FutureBuilder<UserEntity>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _profile = _loadProfile();
                    });
                  },
                  child: const Text('Could not load profile. Retry'),
                ),
              ),
            );
          }
          return _buildConnections(context, snapshot.requireData);
        },
      );
    }

    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      bloc: locator<AuthenticationBloc>(),
      builder: (context, state) => state is Authenticated
          ? _buildConnections(context, state.user)
          : const SizedBox.shrink(),
    );
  }

  Widget _buildConnections(BuildContext context, UserEntity user) {
    return DefaultTabController(
        initialIndex: widget.index,
        length: 2,
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppColor.appWhite,
              leading: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColor.appBlack,
                ),
              ),
              title: Text(
                "@${user.username}",
                style: AppTextStyles.s18(
                    color: AppColor.appBlack, fontType: FontType.BOLD),
              ),
              bottom: const TabBar(
                  labelColor: AppColor.appBlack,
                  unselectedLabelColor: AppColor.appGrey,
                  tabs: [
                    Tab(
                      text: "Followers",
                    ),
                    Tab(
                      text: "Following",
                    )
                  ]),
            ),
            body: TabBarView(children: [
              FollowersScreen(
                key: ValueKey(('followers', user.followers)),
                followers: user.followers,
              ),
              FollowingScreen(
                key: ValueKey(('following', user.following)),
                following: user.following,
              )
            ])));
  }
}
