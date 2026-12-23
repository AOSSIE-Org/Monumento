import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:monumento/application/authentication/authentication_bloc.dart';
import 'package:monumento/domain/entities/user_entity.dart';
import 'package:monumento/presentation/profile_screen/mobile/followers_screen.dart';
import 'package:monumento/presentation/profile_screen/mobile/following_screen.dart';
import 'package:monumento/service_locator.dart';
import 'package:monumento/utils/app_colors.dart';
import 'package:monumento/utils/app_text_styles.dart';

class UserConnectionsScreen extends StatelessWidget {
  final int index;
  final UserEntity? profile;

  const UserConnectionsScreen({super.key, required this.index, this.profile});

  @override
  Widget build(BuildContext context) {
    final viewedProfile = profile;
    if (viewedProfile != null) {
      return _buildConnections(context, viewedProfile);
    }

    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      bloc: locator<AuthenticationBloc>(),
      builder: (context, state) =>
          _buildConnections(context, (state as Authenticated).user),
    );
  }

  Widget _buildConnections(BuildContext context, UserEntity user) {
    return DefaultTabController(
        initialIndex: index,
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
