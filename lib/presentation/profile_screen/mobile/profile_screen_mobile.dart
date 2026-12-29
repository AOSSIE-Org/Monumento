import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:monumento/application/authentication/authentication_bloc.dart';
import 'package:monumento/gen/assets.gen.dart';
import 'package:monumento/presentation/notification/desktop/notification_view_desktop.dart';
import 'package:monumento/presentation/profile_screen/mobile/user_connections_screen.dart';
import 'package:monumento/presentation/profile_screen/mobile/widgets/follow_button.dart';
import 'package:monumento/presentation/profile_screen/mobile/widgets/profile_tabs_view.dart';
import 'package:monumento/presentation/settings/mobile/settings_view_mobile.dart';
import 'package:monumento/service_locator.dart';
import 'package:monumento/utils/app_colors.dart';
import 'package:monumento/utils/app_text_styles.dart';
import 'package:monumento/utils/constants.dart';
import 'package:monumento/utils/custom_mobile_appBar.dart';

class ProfileScreenMobile extends StatefulWidget {
  const ProfileScreenMobile({super.key});

  @override
  State<ProfileScreenMobile> createState() => _ProfileScreenMobileState();
}

class _ProfileScreenMobileState extends State<ProfileScreenMobile>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isAccountOwner = true;

    return Scaffold(
        appBar: CustomMobileAppBar(
          logoPath: Assets.mobile.logoProfile.path,
          actions: [
            IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) {
                      return const NotificationViewDesktop();
                    },
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_outlined,
                color: AppColor.appBlack,
              ),
            ),
            IconButton(
              onPressed: () {
                SettingsBottomSheet().settingsBottomSheet(context);
              },
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColor.appBlack,
              ),
            ),
          ],
        ),
        body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            bloc: locator<AuthenticationBloc>(),
            builder: (context, state) {
              state as Authenticated;
              log(state.user.posts.length.toString());
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                children: [
                                  CircleAvatar(
                                      radius: 40,
                                      backgroundImage:
                                          CachedNetworkImageProvider(
                                        state.user.profilePictureUrl ??
                                            defaultProfilePicture,
                                      )),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              _tabController.animateTo(0);
                                            },
                                            child: Column(
                                              children: [
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    state.user.posts.length
                                                        .toString(),
                                                    style: AppTextStyles.s18(
                                                      color: AppColor.appBlack,
                                                      fontType:
                                                          FontType.SEMI_BOLD,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Text(
                                                  "Posts",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.s12(
                                                    color: AppColor.appGrey,
                                                    fontType: FontType.MEDIUM,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        const UserConnectionsScreen(
                                                          index: 0,
                                                        )),
                                              );
                                            },
                                            child: Column(
                                              children: [
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    state.user.followers.length
                                                        .toString(),
                                                    style: AppTextStyles.s18(
                                                      color: AppColor.appBlack,
                                                      fontType:
                                                          FontType.SEMI_BOLD,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Text(
                                                  "Followers",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.s12(
                                                    color: AppColor.appGrey,
                                                    fontType: FontType.MEDIUM,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        const UserConnectionsScreen(
                                                          index: 1,
                                                        )),
                                              );
                                            },
                                            child: Column(
                                              children: [
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    state.user.following.length
                                                        .toString(),
                                                    style: AppTextStyles.s18(
                                                      color: AppColor.appBlack,
                                                      fontType:
                                                          FontType.SEMI_BOLD,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Text(
                                                  "Following",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.s12(
                                                    color: AppColor.appGrey,
                                                    fontType: FontType.MEDIUM,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ]),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              state.user.name,
                              style: AppTextStyles.s16(
                                color: AppColor.appBlack,
                                fontType: FontType.MEDIUM,
                              ),
                            ),
                            const SizedBox(
                              height: 2,
                            ),
                            Text(
                              '@${state.user.username}',
                              style: AppTextStyles.s12(
                                color: AppColor.appLightGrey,
                                fontType: FontType.REGULAR,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              state.user.status,
                              style: AppTextStyles.s12(
                                color: AppColor.appGrey,
                                fontType: FontType.REGULAR,
                              ),
                            ),
                          ],
                        )),
                    FollowButton(
                        isAccountOwner: isAccountOwner, targetUser: state.user),
                    const Divider(thickness: 2),
                    ProfileTabsView(
                      tabController: _tabController,
                    )
                  ],
                ),
              );
            }));
  }
}
