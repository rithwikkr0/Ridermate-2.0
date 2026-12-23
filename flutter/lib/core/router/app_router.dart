import '../../features/subscription/screens/rider_pro_screen.dart';
import '../../features/community/screens/invite_landing_screen.dart';
import 'package:provider/provider.dart';
import '../../features/safety/controllers/sos_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/rm_nav_controller.dart';

import '../../features/auth/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/add_bike_onboarding_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/permission_screen.dart';
import '../../features/auth/screens/privacy_policy_screen.dart';
import '../../features/auth/screens/terms_screen.dart';
import '../../features/home/screens/dashboard_screen.dart';
import '../../features/home/screens/notification_center_screen.dart';
import '../notifications/screens/notification_settings_screen.dart';
import '../../features/home/screens/weather_details_screen.dart';
import '../../features/rides/screens/ride_history_screen.dart';
import '../../features/rides/screens/ride_summary_screen.dart';
import '../../features/rides/screens/live_ride_tracking_screen.dart';
import '../../features/rides/screens/ride_story_screen.dart';
import '../../features/rides/screens/ride_hud_screen.dart';
import '../../features/rides/screens/ride_calendar_screen.dart';
import '../../features/rides/screens/success_ride_saved_screen.dart';
import '../../features/rides/screens/export_share_screen.dart';
import '../../features/rides/screens/gps_debug_screen.dart';

import '../../features/maps/screens/live_navigation_screen.dart';
import '../../features/maps/screens/search_destination_screen.dart';
import '../../features/maps/screens/route_planning_screen.dart';
import '../../features/maps/screens/route_comparison_screen.dart';
import '../../features/maps/screens/heatmap_explorer_screen.dart';
import '../../features/maps/screens/live_group_map_screen.dart';
import '../../features/maps/screens/navigation_settings_screen.dart';
import '../../features/ai/screens/ai_copilot_home_screen.dart';
import '../../features/ai/screens/ai_listening_screen.dart';
import '../../features/ai/screens/ai_pre_ride_briefing_screen.dart';
import '../../features/ai/screens/ai_post_ride_analysis_screen.dart';
import '../../features/ai/screens/ai_coach_insights_screen.dart';
import '../../features/ai/screens/ai_insights_hub_screen.dart';
import '../../features/analytics/screens/analytics_dashboard_screen.dart';
import '../../features/analytics/screens/analytics_hub_screen.dart';
import '../../features/analytics/screens/performance_trends_screen.dart';
import '../../features/analytics/screens/personal_records_screen.dart';
import '../../features/community/screens/social_feed_screen.dart';
import '../../features/community/screens/friends_home_screen.dart';
import '../../features/community/screens/friend_profile_screen.dart';
import '../../features/community/screens/squads_community_screen.dart';
import '../../features/community/screens/squad_details_screen.dart';
import '../../features/community/screens/group_chat_screen.dart';
import '../../features/community/screens/community_challenges_screen.dart';
import '../../features/community/screens/leaderboard_screen.dart';
import '../../features/community/screens/create_post_screen.dart';
import '../../features/community/screens/saved_posts_screen.dart';
import '../../features/memories/screens/journal_dashboard_screen.dart';
import '../../features/memories/screens/journal_search_screen.dart';
import '../../features/memories/screens/collections_hub_screen.dart';
import '../../features/memories/screens/media_gallery_screen.dart';
import '../../features/memories/screens/photo_viewer_screen.dart';
import '../../features/memories/screens/voice_note_recorder_screen.dart';
import '../../features/memories/screens/create_memory_screen.dart';
import '../../features/memories/screens/memory_map_screen.dart';
import '../../features/memories/screens/memory_detail_screen.dart';
import '../../features/achievements/screens/achievements_screen.dart';
import '../../features/achievements/screens/goals_achievements_screen.dart';
import '../../features/sos/screens/safety_center_screen.dart';
import '../../features/sos/screens/sos_countdown_screen.dart';
import '../../features/sos/screens/arrival_check_in_screen.dart';
import '../../features/sos/screens/handlebar_button_screen.dart';
import '../../features/sos/screens/emergency_contacts_screen.dart';
import '../../features/sos/screens/add_emergency_contact_screen.dart';
import '../../features/sos/screens/emergency_tracking_screen.dart';
import '../../features/sos/screens/safety_history_screen.dart';
import '../../features/sos/screens/safety_settings_screen.dart';
import '../../features/profile/screens/my_profile_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/garage/screens/garage_dashboard_screen.dart';
import '../../features/safety/screens/traffic_points_screen.dart';
import '../../features/settings/screens/settings_home_screen.dart';
import '../../features/settings/screens/appearance_settings_screen.dart';
import '../../features/settings/screens/privacy_security_screen.dart';
import '../../features/settings/screens/help_support_screen.dart';
import '../../features/settings/screens/about_screen.dart';
import '../widgets/rm_bottom_nav.dart';

/// App route names — use these for navigation
class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const addBikeOnboarding = '/auth/add-bike';
  static const otp = '/otp';
  static const resetPassword = '/reset-password';
  static const permission = '/permission';
  static const privacyPolicy = '/privacy-policy';
  static const terms = '/terms';

  // Shell routes
  static const home = '/home';
  static const nav = '/nav';
  static const ride = '/nav'; // alias
  static const memories = '/memories';
  static const journal = '/memories'; // canonical memories route alias
  static const community = '/social';
  static const social = '/social';
  static const coach = '/coach';
  static const stats = '/stats';
  static const profile = '/profile';

  // Sub-routes
  static const notifications = '/notifications';
  static const notificationSettings = '/settings/notifications';
  static const weather = '/weather';
  static const rideHistory = '/rides';
  static const rides = '/rides'; // alias
  static const rideSummary = '/rides/summary';
  static const liveRide = '/rides/live';
  static const rideStory = '/rides/story';
  static const rideHud = '/rides/hud';
  static const rideCalendar = '/rides/calendar';
  static const rideSuccess = '/rides/success';
  static const successRide = '/rides/success'; // alias
  static const export = '/rides/export';
  static const exportShare = '/rides/export'; // alias
  static const liveNavigation = '/nav/live';
  static const searchDest = '/nav/search';
  static const routePlanning = '/nav/route';
  static const routeComparison = '/nav/compare';
  static const heatmap = '/nav/heatmap';
  static const liveGroupMap = '/nav/group-map';
  static const navSettings = '/nav/settings';
  static const aiListening = '/coach/listening';
  static const aiPreRide = '/coach/pre-ride';
  static const aiPostRide = '/coach/post-ride';
  static const aiCoachInsights = '/coach/insights';
  static const aiInsightsHub = '/coach/hub';
  static const analyticsDash = '/stats/analytics';
  static const analyticsHub = '/stats/hub';
  static const perfTrends = '/stats/trends';
  static const personalRecords = '/stats/records';
  static const socialFeed = '/social';
  static const createPost = '/social/create';
  static const savedPosts = '/social/saved';
  static const friends = '/social/friends';
  static const friendProfile = '/social/friend';
  static const squads = '/social/squads';
  static const squadDetails = '/social/squad';
  static const groupChat = '/social/chat';
  static const challenges = '/social/challenges';
  static const leaderboard = '/social/leaderboard';
  static const journalSearch = '/memories/search';
  static const createMemory = '/memories/create';
  static const memoryMap = '/memories/map';
  static const collections = '/memories/collections';
  static const mediaGallery = '/memories/gallery';
  static const photoViewer = '/memories/photo';
  static const memoryDetail = '/memories/detail';
  static const voiceNote = '/memories/voice';
  static const achievements = '/achievements';
  static const goals = '/achievements/goals';
  static const safety = '/safety';
  static const sos = '/safety/sos';
  static const emergencyContacts = '/safety/contacts';
  static const emergencyTracking = '/safety/tracking';
  static const safetyHistory = '/safety/history';
  static const safetySettings = '/safety/settings';
  static const myProfile = '/profile/me';
  static const editProfile = '/profile/edit';
  static const garage = '/profile/garage';
  static const safetyPoints = '/profile/safety-points';
  static const settings = '/settings';
  static const appearance = '/settings/appearance';
  static const privacySecurity = '/settings/privacy';
  static const helpSupport = '/settings/help';
  static const about = '/settings/about';
  static const gpsDebug = '/gps-debug';
}

/// Shell scaffold with bottom nav
class _MainShell extends StatefulWidget {
  const _MainShell({required this.child, required this.navigationShell});
  final Widget child;
  final StatefulNavigationShell navigationShell;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  final _navCtrl = RmNavController();

  @override
  void dispose() {
    _navCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final classic = const bool.fromEnvironment(
      'CLASSIC_NAV',
      defaultValue: true,
    );
    final isRootTab =
        currentPath == AppRoutes.home ||
        currentPath == AppRoutes.nav ||
        currentPath == AppRoutes.memories ||
        currentPath == AppRoutes.social ||
        currentPath == AppRoutes.profile;
    if (!classic) {
      final show = [
        '/home',
        '/ride',
        '/garage',
        '/profile',
      ].contains(currentPath);
      return RmNavScope(
        controller: _navCtrl,
        child: Scaffold(
          body: widget.child,
          bottomNavigationBar: show
              ? RiderNavigation(
                  index: widget.navigationShell.currentIndex,
                  select: (i) =>
                      widget.navigationShell.goBranch(i, initialLocation: true),
                )
              : null,
        ),
      );
    }

    return RmNavScope(
      controller: _navCtrl,
      child: ListenableBuilder(
        listenable: _navCtrl,
        builder: (context, _) {
          return Scaffold(
            body: Stack(
              children: [
                // Page content — each page uses RmScrollBody to hook in
                widget.child,

                RmBottomNav(
                  currentIndex: widget.navigationShell.currentIndex.clamp(0, 4),
                  visible: _navCtrl.visible && isRootTab,
                  onTap: (i) {
                    // Always restore nav on explicit tab tap
                    _navCtrl.forceShow();
                    widget.navigationShell.goBranch(
                      i,
                      initialLocation: i == widget.navigationShell.currentIndex,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// GoRouter configuration
final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  redirect: (context, state) {
    if (state.uri.path == '/weather') return '/weather-status';
    if (const bool.fromEnvironment('EXTENDED_CATALOG', defaultValue: true)) {
      return null;
    }
    final path = state.uri.path;
    if (path == '/nav/compare') {
      return '/nav/route';
    }
    if ([
      '/stats',
      '/stats/hub',
      '/stats/trends',
      '/stats/records',
      '/coach/post-ride',
      '/coach/insights',
      '/coach/hub',
      '/profile/safety-points',
    ].contains(path)) {
      return '/ride-insights';
    }
    if (['/rides/story', '/rides/export'].contains(path)) {
      return '/rides/summary';
    }
    if (path == '/rides/calendar') return '/rides';
    if (path == '/rides/hud') return '/ride';
    if (path == '/weather' || path == '/home/weather') return '/weather-status';
    if (path == '/coach' || path.startsWith('/coach/')) return '/assistant';
    if ([
      '/social',
      '/social/challenges',
      '/social/leaderboard',
      '/social/chat',
      '/social/friend',
      '/social/create',
      '/social/saved',
      '/achievements',
      '/achievements/goals',
    ].contains(path)) {
      return '/ride';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/pro', builder: (_, _) => const RiderProScreen()),
    for (final path in ['/join', '/invite'])
      GoRoute(
        path: path,
        builder: (_, state) => InviteLandingScreen(
          referralCode: state.uri.queryParameters['ref'] ?? '',
        ),
      ),
    GoRoute(path: '/assistant', builder: (_, _) => const RiderHelp()),
    GoRoute(
      path: '/weather-status',
      builder: (_, _) => const RiderHelp(weather: true),
    ),
    // ── Auth & Onboarding ──────────────────────────────────
    GoRoute(path: AppRoutes.splash, builder: (c, s) => const SplashScreen()),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (c, s) => const OnboardingScreen(),
    ),
    GoRoute(path: AppRoutes.login, builder: (c, s) => const LoginScreen()),
    GoRoute(
      path: AppRoutes.register,
      builder: (c, s) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.addBikeOnboarding,
      builder: (c, s) => const AddBikeOnboardingScreen(),
    ),
    GoRoute(path: AppRoutes.otp, builder: (c, s) => const OtpScreen()),
    GoRoute(
      path: AppRoutes.resetPassword,
      builder: (c, s) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.permission,
      builder: (c, s) => const PermissionScreen(),
    ),
    GoRoute(
      path: AppRoutes.privacyPolicy,
      builder: (c, s) => const PrivacyPolicyScreen(),
    ),
    GoRoute(path: AppRoutes.terms, builder: (c, s) => const TermsScreen()),

    // ── Main Shell (Bottom Nav) ───────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _MainShell(navigationShell: navigationShell, child: navigationShell),
      branches: [
        // Branch 0: Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (c, s) => const DashboardScreen(
                shellReservesNavigation: !bool.fromEnvironment(
                  'CLASSIC_NAV',
                  defaultValue: true,
                ),
              ),
              routes: [
                GoRoute(
                  path: 'notifications',
                  builder: (c, s) => const NotificationCenterScreen(),
                ),
                GoRoute(
                  path: 'weather',
                  builder: (c, s) => const WeatherDetailsScreen(),
                ),
              ],
            ),
          ],
        ),

        // Branch 1: Nav / Maps — opens RoutePlanningScreen directly with FROM/TO
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.nav,
              builder: (c, s) {
                // Parse optional query params for pre-filled origin/destination
                final startTitle = s.uri.queryParameters['startTitle'];
                final startLat = double.tryParse(
                  s.uri.queryParameters['startLat'] ?? '',
                );
                final startLng = double.tryParse(
                  s.uri.queryParameters['startLng'] ?? '',
                );
                final destTitle = s.uri.queryParameters['destTitle'];
                final destLat = double.tryParse(
                  s.uri.queryParameters['destLat'] ?? '',
                );
                final destLng = double.tryParse(
                  s.uri.queryParameters['destLng'] ?? '',
                );
                return RoutePlanningScreen(
                  startTitle: startTitle,
                  startLat: startLat,
                  startLng: startLng,
                  destTitle: destTitle,
                  destLat: destLat,
                  destLng: destLng,
                );
              },
              routes: [
                GoRoute(
                  path: 'search',
                  builder: (c, s) {
                    final mode = s.uri.queryParameters['mode'] ?? 'destination';
                    return SearchDestinationScreen(mode: mode);
                  },
                ),
                GoRoute(
                  path: 'live',
                  builder: (c, s) => const LiveNavigationScreen(),
                ),
                GoRoute(
                  path: 'compare',
                  builder: (c, s) => const RouteComparisonScreen(),
                ),
                GoRoute(
                  path: 'heatmap',
                  builder: (c, s) => const HeatmapExplorerScreen(),
                ),
                GoRoute(
                  path: 'group-map',
                  builder: (c, s) => const LiveGroupMapScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (c, s) => const NavigationSettingsScreen(),
                ),
              ],
            ),
          ],
        ),

        // Branch 2: Memories / Journal
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.memories,
              builder: (c, s) => const JournalDashboardScreen(),
              routes: [
                GoRoute(
                  path: 'search',
                  builder: (c, s) => const JournalSearchScreen(),
                ),
                GoRoute(
                  path: 'create',
                  builder: (c, s) => const CreateMemoryScreen(),
                ),
                GoRoute(
                  path: 'map',
                  builder: (c, s) => const MemoryMapScreen(),
                ),
                GoRoute(
                  path: 'collections',
                  builder: (c, s) => const CollectionsHubScreen(),
                ),
                GoRoute(
                  path: 'gallery',
                  builder: (c, s) => const MediaGalleryScreen(),
                ),
                GoRoute(
                  path: 'photo',
                  builder: (c, s) => const PhotoViewerScreen(),
                ),
                GoRoute(
                  path: 'detail',
                  builder: (c, s) => const MemoryDetailScreen(),
                ),
                GoRoute(
                  path: 'voice',
                  builder: (c, s) => const VoiceNoteRecorderScreen(),
                ),
              ],
            ),
          ],
        ),

        // Branch 3: Community
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.social,
              builder: (c, s) => const SocialFeedScreen(),
              routes: [
                GoRoute(
                  path: 'friends',
                  builder: (c, s) => const FriendsHomeScreen(),
                ),
                GoRoute(
                  path: 'squads',
                  builder: (c, s) => const SquadsCommunityScreen(),
                ),
                GoRoute(
                  path: 'challenges',
                  builder: (c, s) => const CommunityChallengesScreen(),
                ),
                GoRoute(
                  path: 'leaderboard',
                  builder: (c, s) => const LeaderboardScreen(),
                ),
              ],
            ),
          ],
        ),

        // Branch 4: Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (c, s) => const MyProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (c, s) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'garage',
                  builder: (c, s) => const GarageDashboardScreen(),
                ),
                GoRoute(
                  path: 'friends',
                  builder: (c, s) => const FriendsHomeScreen(),
                ),
                GoRoute(
                  path: 'safety-points',
                  builder: (c, s) => const TrafficPointsScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/ride', builder: (_, _) => const RideHub())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/garage',
              builder: (_, _) => const GarageDashboardScreen(),
            ),
          ],
        ),
      ],
    ),

    // ── Full-screen & Secondary routes (outside shell) ──
    GoRoute(
      path: AppRoutes.routePlanning,
      builder: (_, _) => const RoutePlanningScreen(),
    ),
    GoRoute(
      path: '/ride-insights',
      builder: (_, _) => const LocalRideInsights(),
    ),
    GoRoute(
      path: AppRoutes.coach,
      builder: (c, s) => const AiCopilotHomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.aiListening,
      builder: (c, s) => const AiListeningScreen(),
    ),
    GoRoute(
      path: AppRoutes.aiPreRide,
      builder: (c, s) => const AiPreRideBriefingScreen(),
    ),
    GoRoute(
      path: AppRoutes.aiPostRide,
      builder: (c, s) => const AiPostRideAnalysisScreen(),
    ),
    GoRoute(
      path: AppRoutes.aiCoachInsights,
      builder: (c, s) => const AiCoachInsightsScreen(),
    ),
    GoRoute(
      path: AppRoutes.aiInsightsHub,
      builder: (c, s) => const AiInsightsHubScreen(),
    ),
    GoRoute(
      path: AppRoutes.stats,
      builder: (c, s) => const AnalyticsDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.analyticsHub,
      builder: (c, s) => const AnalyticsHubScreen(),
    ),
    GoRoute(
      path: AppRoutes.perfTrends,
      builder: (c, s) => const PerformanceTrendsScreen(),
    ),
    GoRoute(
      path: AppRoutes.personalRecords,
      builder: (c, s) => const PersonalRecordsScreen(),
    ),
    GoRoute(
      path: AppRoutes.rideHistory,
      builder: (c, s) => const RideHistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.rideSummary,
      builder: (c, s) => const RideSummaryScreen(),
    ),
    GoRoute(
      path: AppRoutes.liveRide,
      builder: (c, s) => const LiveRideTrackingScreen(),
    ),
    GoRoute(
      path: AppRoutes.rideStory,
      builder: (c, s) => const RideStoryScreen(),
    ),
    GoRoute(path: AppRoutes.rideHud, builder: (c, s) => const RideHudScreen()),
    GoRoute(
      path: AppRoutes.rideCalendar,
      builder: (c, s) => const RideCalendarScreen(),
    ),
    GoRoute(
      path: AppRoutes.rideSuccess,
      builder: (c, s) => const SuccessRideSavedScreen(),
    ),
    GoRoute(
      path: AppRoutes.export,
      builder: (c, s) => const ExportShareScreen(),
    ),
    GoRoute(
      path: AppRoutes.socialFeed,
      builder: (c, s) => const SocialFeedScreen(),
    ),
    GoRoute(
      path: AppRoutes.createPost,
      builder: (c, s) => const CreatePostScreen(),
    ),
    GoRoute(
      path: AppRoutes.savedPosts,
      builder: (c, s) => const SavedPostsScreen(),
    ),
    GoRoute(
      path: AppRoutes.friends,
      builder: (c, s) => const FriendsHomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.friendProfile,
      builder: (c, s) => const FriendProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.squads,
      builder: (c, s) => const SquadsCommunityScreen(),
    ),
    GoRoute(
      path: AppRoutes.squadDetails,
      builder: (c, s) => const SquadDetailsScreen(),
    ),
    GoRoute(
      path: AppRoutes.groupChat,
      builder: (c, s) => const GroupChatScreen(),
    ),
    GoRoute(
      path: AppRoutes.challenges,
      builder: (c, s) => const CommunityChallengesScreen(),
    ),
    GoRoute(
      path: AppRoutes.leaderboard,
      builder: (c, s) => const LeaderboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.journal,
      builder: (c, s) => const JournalDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.journalSearch,
      builder: (c, s) => const JournalSearchScreen(),
    ),
    GoRoute(
      path: AppRoutes.createMemory,
      builder: (c, s) => const CreateMemoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.memoryMap,
      builder: (c, s) => const MemoryMapScreen(),
    ),
    GoRoute(
      path: AppRoutes.collections,
      builder: (c, s) => const CollectionsHubScreen(),
    ),
    GoRoute(
      path: AppRoutes.mediaGallery,
      builder: (c, s) => const MediaGalleryScreen(),
    ),
    GoRoute(
      path: AppRoutes.photoViewer,
      builder: (c, s) => const PhotoViewerScreen(),
    ),
    GoRoute(
      path: AppRoutes.memoryDetail,
      builder: (c, s) => const MemoryDetailScreen(),
    ),
    GoRoute(
      path: AppRoutes.voiceNote,
      builder: (c, s) => const VoiceNoteRecorderScreen(),
    ),
    // Legacy /journal/... path aliases
    GoRoute(
      path: '/journal/search',
      builder: (c, s) => const JournalSearchScreen(),
    ),
    GoRoute(
      path: '/journal/create',
      builder: (c, s) => const CreateMemoryScreen(),
    ),
    GoRoute(path: '/journal/map', builder: (c, s) => const MemoryMapScreen()),
    GoRoute(
      path: '/journal/collections',
      builder: (c, s) => const CollectionsHubScreen(),
    ),
    GoRoute(
      path: '/journal/gallery',
      builder: (c, s) => const MediaGalleryScreen(),
    ),
    GoRoute(
      path: '/journal/photo',
      builder: (c, s) => const PhotoViewerScreen(),
    ),
    GoRoute(
      path: '/journal/detail',
      builder: (c, s) => const MemoryDetailScreen(),
    ),
    GoRoute(
      path: '/journal/voice',
      builder: (c, s) => const VoiceNoteRecorderScreen(),
    ),
    GoRoute(
      path: AppRoutes.achievements,
      builder: (c, s) => const AchievementsScreen(),
    ),
    GoRoute(
      path: AppRoutes.goals,
      builder: (c, s) => const GoalsAchievementsScreen(),
    ),
    GoRoute(
      path: AppRoutes.safety,
      builder: (c, s) => const SafetyCenterScreen(),
    ),
    GoRoute(
      path: AppRoutes.sos,
      builder: (c, s) =>
          c.read<SosController>().sosState == SosState.countdown ||
              c.read<SosController>().sosState == SosState.activeEmergency
          ? const SosCountdownScreen(start: false)
          : const SafetySettingsScreen(),
    ),
    GoRoute(
      path: '/safety/handlebar',
      builder: (c, s) => const HandlebarButtonScreen(),
    ),
    GoRoute(
      path: '/safety/arrival',
      builder: (c, s) => const ArrivalCheckInScreen(),
    ),
    GoRoute(
      path: '/sos/countdown',
      builder: (c, s) =>
          c.read<SosController>().sosState == SosState.countdown ||
              c.read<SosController>().sosState == SosState.activeEmergency
          ? const SosCountdownScreen(start: false)
          : const SafetySettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.emergencyContacts,
      builder: (c, s) => const EmergencyContactsScreen(),
    ),
    GoRoute(
      path: '/sos/contacts',
      builder: (c, s) => const EmergencyContactsScreen(),
    ),
    GoRoute(
      path: '/sos/add-contact',
      builder: (c, s) => const AddEditEmergencyContactScreen(),
    ),
    GoRoute(
      path: AppRoutes.emergencyTracking,
      builder: (c, s) => const EmergencyTrackingScreen(),
    ),
    GoRoute(
      path: '/sos/tracking',
      builder: (c, s) => const EmergencyTrackingScreen(),
    ),
    GoRoute(
      path: AppRoutes.safetyHistory,
      builder: (c, s) => const SafetyHistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.safetySettings,
      builder: (c, s) => const SafetySettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.editProfile,
      builder: (c, s) => const EditProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.garage,
      builder: (c, s) => const GarageDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.safetyPoints,
      builder: (c, s) => const TrafficPointsScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (c, s) => const SettingsHomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.notificationSettings,
      builder: (c, s) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.appearance,
      builder: (c, s) => const AppearanceSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.privacySecurity,
      builder: (c, s) => const PrivacySecurityScreen(),
    ),
    GoRoute(
      path: AppRoutes.helpSupport,
      builder: (c, s) => const HelpSupportScreen(),
    ),
    GoRoute(path: AppRoutes.about, builder: (c, s) => const AboutScreen()),
    GoRoute(
      path: AppRoutes.gpsDebug,
      builder: (c, s) => const GpsDebugScreen(),
    ),
  ],
);
