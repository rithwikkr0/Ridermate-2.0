# Static route references

| Route constant | Path | Source references | Access status |
| --- | --- | --- | --- |
| splash | / | notification_center_screen, network_service | Check UI |
| onboarding | /onboarding | splash_screen | Check UI |
| login | /login | privacy_security_screen, settings_home_screen, my_profile_screen, onboarding_screen, otp_screen, register_screen | Check UI |
| register | /register | onboarding_screen, login_screen | Check UI |
| addBikeOnboarding | /auth/add-bike | login_screen, register_screen | Check UI |
| otp | /otp | No direct reference | Audit alias or orphan |
| resetPassword | /reset-password | privacy_security_screen, login_screen | Check UI |
| permission | /permission | No direct reference | Audit alias or orphan |
| privacyPolicy | /privacy-policy | rider_pro_screen, settings_home_screen | Check UI |
| terms | /terms | rider_pro_screen, settings_home_screen, register_screen | Check UI |
| home | /home | ride_summary_screen, success_ride_saved_screen, live_group_map_screen, dashboard_screen, add_bike_onboarding_screen, login_screen, permission_screen, splash_screen, ai_copilot_home_screen | Check UI |
| nav | /nav | settings_home_screen | Check UI |
| ride | /nav | export_share_screen, live_ride_tracking_screen, ride_history_screen, ride_summary_screen, success_ride_saved_screen, my_profile_screen, dashboard_screen | Check UI |
| memories | /memories | ride_history_screen, my_profile_screen, create_memory_screen, dashboard_screen | Check UI |
| journal | /memories | journal_dashboard_screen | Check UI |
| community | /social | notification_service | Check UI |
| social | /social | create_post_screen, notification_service | Check UI |
| coach | /coach | main, dashboard_screen | Check UI |
| stats | /stats | main | Check UI |
| profile | /profile | settings_home_screen, edit_profile_screen, garage_dashboard_screen | Check UI |
| notifications | /notifications | dashboard_screen | Check UI |
| notificationSettings | /settings/notifications | settings_home_screen, my_profile_screen, notification_center_screen | Check UI |
| weather | /weather | dashboard_screen | Check UI |
| rideHistory | /rides | ride_summary_screen, success_ride_saved_screen, my_profile_screen, dashboard_screen | Check UI |
| rides | /rides | No direct reference | Audit alias or orphan |
| rideSummary | /rides/summary | live_ride_tracking_screen, ride_history_screen, success_ride_saved_screen, notification_service | Check UI |
| liveRide | /rides/live | route_planning_screen, dashboard_screen, ai_pre_ride_briefing_screen, notification_service | Check UI |
| rideStory | /rides/story | main, export_share_screen | Check UI |
| rideHud | /rides/hud | main, dashboard_screen | Check UI |
| rideCalendar | /rides/calendar | dashboard_screen | Check UI |
| rideSuccess | /rides/success | No direct reference | Audit alias or orphan |
| successRide | /rides/success | ride_summary_screen | Check UI |
| export | /rides/export | main | Check UI |
| exportShare | /rides/export | main | Check UI |
| liveNavigation | /nav/live | main | Check UI |
| searchDest | /nav/search | route_planning_screen | Check UI |
| routePlanning | /nav/route | dashboard_screen | Check UI |
| routeComparison | /nav/compare | main | Check UI |
| heatmap | /nav/heatmap | main | Check UI |
| liveGroupMap | /nav/group-map | route_planning_screen, dashboard_screen | Check UI |
| navSettings | /nav/settings | settings_home_screen | Check UI |
| aiListening | /coach/listening | ai_copilot_home_screen | Check UI |
| aiPreRide | /coach/pre-ride | No direct reference | Audit alias or orphan |
| aiPostRide | /coach/post-ride | No direct reference | Audit alias or orphan |
| aiCoachInsights | /coach/insights | No direct reference | Audit alias or orphan |
| aiInsightsHub | /coach/hub | notification_service | Check UI |
| analyticsDash | /stats/analytics | No direct reference | Audit alias or orphan |
| analyticsHub | /stats/hub | dashboard_screen, analytics_dashboard_screen | Check UI |
| perfTrends | /stats/trends | analytics_hub_screen | Check UI |
| personalRecords | /stats/records | analytics_hub_screen | Check UI |
| socialFeed | /social | notification_service | Check UI |
| createPost | /social/create | memory_detail_screen | Check UI |
| savedPosts | /social/saved | my_profile_screen | Check UI |
| friends | /social/friends | my_profile_screen, dashboard_screen, invite_landing_screen, social_feed_screen | Check UI |
| friendProfile | /social/friend | No direct reference | Audit alias or orphan |
| squads | /social/squads | dashboard_screen, invite_landing_screen, social_feed_screen | Check UI |
| squadDetails | /social/squad | No direct reference | Audit alias or orphan |
| groupChat | /social/chat | friend_profile_screen | Check UI |
| challenges | /social/challenges | main | Check UI |
| leaderboard | /social/leaderboard | main | Check UI |
| journalSearch | /memories/search | journal_dashboard_screen | Check UI |
| createMemory | /memories/create | ride_summary_screen, collections_hub_screen, journal_dashboard_screen, media_gallery_screen, memory_detail_screen, photo_viewer_screen | Check UI |
| memoryMap | /memories/map | my_profile_screen, journal_dashboard_screen, memory_detail_screen, photo_viewer_screen | Check UI |
| collections | /memories/collections | No direct reference | Audit alias or orphan |
| mediaGallery | /memories/gallery | collections_hub_screen, journal_dashboard_screen | Check UI |
| photoViewer | /memories/photo | memory_detail_screen | Check UI |
| memoryDetail | /memories/detail | journal_dashboard_screen, journal_search_screen, media_gallery_screen, memory_map_screen, notification_center_screen, notification_service | Check UI |
| voiceNote | /memories/voice | No direct reference | Audit alias or orphan |
| achievements | /achievements | main, my_profile_screen, dashboard_screen, notification_service | Check UI |
| goals | /achievements/goals | No direct reference | Audit alias or orphan |
| safety | /safety | safety_center_screen, settings_home_screen, my_profile_screen, dashboard_screen, analytics_hub_screen, notification_service | Check UI |
| sos | /safety/sos | dashboard_screen | Check UI |
| emergencyContacts | /safety/contacts | safety_center_screen, settings_home_screen, my_profile_screen | Check UI |
| emergencyTracking | /safety/tracking | notification_center_screen, notification_service | Check UI |
| safetyHistory | /safety/history | safety_center_screen, safety_settings_screen | Check UI |
| safetySettings | /safety/settings | emergency_tracking_screen, safety_center_screen, settings_home_screen, my_profile_screen, dashboard_screen | Check UI |
| myProfile | /profile/me | No direct reference | Audit alias or orphan |
| editProfile | /profile/edit | settings_home_screen, my_profile_screen | Check UI |
| garage | /profile/garage | my_profile_screen, dashboard_screen, analytics_hub_screen | Check UI |
| safetyPoints | /profile/safety-points | main, my_profile_screen | Check UI |
| settings | /settings | privacy_security_screen, my_profile_screen, notification_settings_screen | Check UI |
| appearance | /settings/appearance | settings_home_screen, my_profile_screen | Check UI |
| privacySecurity | /settings/privacy | settings_home_screen, my_profile_screen | Check UI |
| helpSupport | /settings/help | settings_home_screen, my_profile_screen | Check UI |
| about | /settings/about | settings_home_screen, my_profile_screen | Check UI |
| gpsDebug | /gps-debug | settings_home_screen | Check UI |