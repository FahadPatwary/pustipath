import 'package:flutter/material.dart';

// Auth
import 'package:pushtipath_app/features/auth/screens/splash_screen.dart';
import 'package:pushtipath_app/features/auth/screens/language_selection_screen.dart';
import 'package:pushtipath_app/features/auth/screens/onboarding1_screen.dart';
import 'package:pushtipath_app/features/auth/screens/login_screen.dart';
import 'package:pushtipath_app/features/auth/screens/registration_screen.dart';
import 'package:pushtipath_app/features/auth/screens/otp_request_screen.dart';
import 'package:pushtipath_app/features/auth/screens/otp_verification_screen.dart';
import 'package:pushtipath_app/features/auth/screens/reset_password_screen.dart';

// Home
import 'package:pushtipath_app/features/home/screens/home_mother_screen.dart';
import 'package:pushtipath_app/features/home/screens/home_chw_screen.dart';
import 'package:pushtipath_app/features/home/screens/home_volunteer_screen.dart';
import 'package:pushtipath_app/features/home/screens/chw_verification_screen.dart';

// Dashboard
import 'package:pushtipath_app/features/dashboard/screens/mother_dashboard_screen.dart';
import 'package:pushtipath_app/features/dashboard/screens/chw_dashboard_screen.dart';
import 'package:pushtipath_app/features/dashboard/screens/volunteer_dashboard_screen.dart';

// Children
import 'package:pushtipath_app/features/children/screens/add_child_screen.dart';
import 'package:pushtipath_app/features/children/screens/child_detailed_profile_screen.dart';
import 'package:pushtipath_app/features/children/screens/progress_tracker_screen.dart';

// Scan — Module 1
import 'package:pushtipath_app/features/scan/screens/anthropometric_input_screen.dart';
import 'package:pushtipath_app/features/scan/screens/scan_entry_screen.dart';
import 'package:pushtipath_app/features/scan/screens/face_capture_screen.dart';
import 'package:pushtipath_app/features/scan/screens/arm_capture_screen.dart';
import 'package:pushtipath_app/features/scan/screens/ai_processing_screen.dart';
import 'package:pushtipath_app/features/scan/screens/result_normal_screen.dart';
import 'package:pushtipath_app/features/scan/screens/result_moderate_screen.dart';
import 'package:pushtipath_app/features/scan/screens/result_severe_screen.dart';
import 'package:pushtipath_app/features/scan/screens/post_scan_summary_screen.dart';
import 'package:pushtipath_app/features/scan/screens/referral_letter_screen.dart';
import 'package:pushtipath_app/features/scan/screens/notifications_center_screen.dart';

// Academy — Module 2
import 'package:pushtipath_app/features/academy/screens/academy_home_screen.dart';
import 'package:pushtipath_app/features/academy/screens/topic_browser_screen.dart';
import 'package:pushtipath_app/features/academy/screens/lesson_landing_screen.dart';
import 'package:pushtipath_app/features/academy/screens/video_player_screen.dart';
import 'package:pushtipath_app/features/academy/screens/interactive_quiz_screen.dart';
import 'package:pushtipath_app/features/academy/screens/quiz_results_screen.dart';
import 'package:pushtipath_app/features/academy/screens/badge_gallery_screen.dart';
import 'package:pushtipath_app/features/academy/screens/voucher_redemption_screen.dart';
import 'package:pushtipath_app/features/academy/screens/module_learning_screen.dart';
import 'package:pushtipath_app/features/academy/screens/lesson_content_screen.dart';
import 'package:pushtipath_app/features/academy/screens/lesson_quiz_screen.dart';

// Community — Module 3
import 'package:pushtipath_app/features/community/screens/help_request_map_screen.dart';
import 'package:pushtipath_app/features/community/screens/request_tracking_screen.dart';
import 'package:pushtipath_app/features/community/screens/community_heatmap_screen.dart';
import 'package:pushtipath_app/features/community/screens/volunteer_tasks_screen.dart';
import 'package:pushtipath_app/features/community/screens/chw_task_management_screen.dart';
import 'package:pushtipath_app/features/community/screens/family_sharing_screen.dart';
import 'package:pushtipath_app/features/community/screens/chat_list_screen.dart';
import 'package:pushtipath_app/features/community/screens/chat_screen.dart';
import 'package:pushtipath_app/features/community/screens/emergency_help_screen.dart';
import 'package:pushtipath_app/features/community/screens/active_helpers_screen.dart';

// Growth chart
import 'package:pushtipath_app/features/growth/screens/growth_chart_screen.dart';

// AI Chatbot
import 'package:pushtipath_app/features/chat/screens/ai_chatbot_screen.dart';

// Nutrition
import 'package:pushtipath_app/features/nutrition/screens/action_plan_hub_screen.dart';
import 'package:pushtipath_app/features/nutrition/screens/local_recipes_screen.dart';

// Settings
import 'package:pushtipath_app/features/settings/screens/settings_screen.dart';
import 'package:pushtipath_app/features/settings/screens/impact_about_screen.dart';
import 'package:pushtipath_app/features/settings/screens/profile_setup_screen.dart';
import 'package:pushtipath_app/features/settings/screens/demo_end_screen.dart';
import 'package:pushtipath_app/features/settings/screens/user_profile_screen.dart';

abstract final class AppRouter {
  static const splash = '/';
  static const language = '/language';
  static const onboarding1 = '/onboarding1';
  static const onboarding2 = '/onboarding2';
  static const onboarding3 = '/onboarding3';
  static const login = '/login';
  static const registration = '/registration';
  static const otpRequest = '/otp_request';
  static const otpVerify = '/otp_verify';
  static const resetPassword = '/reset_password';
  static const profile = '/profile';
  static const homeMother = '/home_mother';
  static const homeChw = '/home_chw';
  static const homeVolunteer = '/home_volunteer';
  static const chwVerification = '/chw_verification';
  static const motherDashboard = '/mother_dashboard';
  static const chwDashboard = '/chw_dashboard';
  static const volunteerDashboard = '/volunteer_dashboard';
  static const addChild = '/add_child';
  static const childProfile = '/child_profile';
  static const progressTracker = '/progress_tracker';
  static const scanEntry = '/scan_entry';
  static const anthropometricInput = '/anthropometric_input';
  static const faceCapture = '/face_capture';
  static const armCapture = '/arm_capture';
  static const aiProcessing = '/ai_processing';
  static const resultNormal = '/result_normal';
  static const resultModerate = '/result_moderate';
  static const resultSevere = '/result_severe';
  static const postScanSummary = '/post_scan_summary';
  static const referralLetter = '/referral_letter';
  static const notifications = '/notifications';
  static const academyHome = '/academy_home';
  static const topicBrowser = '/topic_browser';
  static const lessonLanding = '/lesson_landing';
  static const videoPlayer = '/video_player';
  static const interactiveQuiz = '/interactive_quiz';
  static const quizResults = '/quiz_results';
  static const badgeGallery = '/badge_gallery';
  static const voucherRedemption = '/voucher_redemption';
  static const moduleLearning = '/module_learning';
  static const lessonContent = '/lesson_content';
  static const lessonQuiz = '/lesson_quiz';
  static const helpRequestMap = '/help_request_map';
  static const requestTracking = '/request_tracking';
  static const communityHeatmap = '/community_heatmap';
  static const activeHelpers = '/active_helpers';
  static const volunteerTasks = '/volunteer_tasks';
  static const chwTasks = '/chw_tasks';
  static const familySharing = '/family_sharing';
  static const chatList = '/chat_list';
  static const chat = '/chat';
  static const emergencyHelp = '/emergency_help';
  static const growthChart = '/growth_chart';
  static const aiChatbot = '/ai_chatbot';
  static const actionPlanHub = '/action_plan_hub';
  static const localRecipes = '/local_recipes';
  static const settings = '/settings';
  static const impactAbout = '/impact_about';
  static const profileSetup = '/profile_setup';
  static const demoEnd = '/demo_end';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        language: (_) => const LanguageSelectionScreen(),
        onboarding1: (_) => const Onboarding1Screen(),
        onboarding2: (_) => Onboarding2Screen(),
        onboarding3: (_) => Onboarding3Screen(),
        login: (_) => const LoginScreenSimple(),
        '/login_simple': (_) => const LoginScreenSimple(),
        registration: (_) => const RegistrationScreenSimple(),
        '/registration_simple': (_) => const RegistrationScreenSimple(),
        otpRequest: (_) => const OtpRequestScreen(),
        otpVerify: (_) => const OtpVerificationScreen(),
        resetPassword: (_) => const ResetPasswordScreen(),
        profile: (_) => const UserProfileScreen(),
        homeMother: (_) => const HomeMotherScreen(),
        homeChw: (_) => const HomeChwScreen(),
        homeVolunteer: (_) => const HomeVolunteerScreen(),
        chwVerification: (_) => const ChwVerificationScreen(),
        motherDashboard: (_) => const MotherDashboardScreen(),
        chwDashboard: (_) => const ChwDashboardScreen(),
        volunteerDashboard: (_) => const VolunteerDashboardScreen(),
        addChild: (_) => const AddChildScreen(),
        childProfile: (_) => const ChildDetailedProfileScreen(),
        progressTracker: (_) => const ProgressTrackerScreen(),
        scanEntry: (_) => const ScanEntryScreen(),
        anthropometricInput: (_) => const AnthropometricInputScreen(),
        faceCapture: (_) => const FaceCaptureScreen(),
        armCapture: (_) => const ArmCaptureScreen(),
        aiProcessing: (_) => const AiProcessingScreen(),
        resultNormal: (_) => const ResultNormalScreen(),
        resultModerate: (_) => const ResultModerateRiskScreen(),
        resultSevere: (_) => const ResultSevereRiskScreen(),
        postScanSummary: (_) => const PostScanSummaryScreen(),
        referralLetter: (_) => const ReferralLetterScreen(),
        notifications: (_) => const NotificationsCenterScreen(),
        academyHome: (_) => const AcademyHomeScreen(),
        topicBrowser: (_) => const TopicBrowserScreen(),
        lessonLanding: (_) => const LessonLandingScreen(),
        videoPlayer: (_) => const VideoPlayerScreen(),
        interactiveQuiz: (_) => const InteractiveQuizScreen(),
        quizResults: (_) => const QuizResultsScreen(),
        badgeGallery: (_) => const BadgeGalleryScreen(),
        voucherRedemption: (_) => const VoucherRedemptionScreen(),
        moduleLearning: (_) => const ModuleLearningScreen(),
        lessonContent: (_) => const LessonContentScreen(),
        lessonQuiz: (_) => const LessonQuizScreen(),
        helpRequestMap: (_) => const HelpRequestMapScreen(),
        requestTracking: (_) => const RequestTrackingScreen(),
        communityHeatmap: (_) => const CommunityHeatmapScreen(),
        activeHelpers: (_) => const ActiveHelpersScreen(),
        volunteerTasks: (_) => const VolunteerTasksScreen(),
        chwTasks: (_) => const ChwTaskManagementScreen(),
        familySharing: (_) => const FamilySharingScreen(),
        chatList: (_) => const ChatListScreen(),
        chat: (_) => const ChatScreen(),
        emergencyHelp: (_) => const EmergencyHelpScreen(),
        growthChart: (_) => const GrowthChartScreen(),
        aiChatbot: (_) => const AiChatbotScreen(),
        actionPlanHub: (_) => const ActionPlanHubScreen(),
        localRecipes: (_) => const LocalRecipesScreen(),
        settings: (_) => const SettingsScreen(),
        impactAbout: (_) => const ImpactAboutScreen(),
        profileSetup: (_) => const ProfileSetupScreen(),
        demoEnd: (_) => const DemoEndScreen(),
      };
}
