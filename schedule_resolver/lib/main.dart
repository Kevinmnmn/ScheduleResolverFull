import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/schedule_provider.dart';
import 'services/ai_schedule_service.dart';
import 'screens/dashboard_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        ChangeNotifierProvider(create: (_) => AiScheduleService()),
      ],
      child: const ScheduleResolverApp(),
    ),
  );
}

class ScheduleResolverApp extends StatelessWidget {
  const ScheduleResolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Schedule Resolver',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.light,
        ).copyWith(
          surface: AppColors.surface,
          primary: AppColors.accent,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme)
            .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppColors.accent,
          thumbColor: AppColors.accent,
          inactiveTrackColor: AppColors.accent.withOpacity(0.2),
          overlayColor: AppColors.accent.withOpacity(0.1),
          valueIndicatorColor: AppColors.accent,
          valueIndicatorTextStyle: const TextStyle(color: Colors.white),
        ),
      ),
      home: const DashboardScreens(),
    );
  }
}

class AppColors {
  // Backgrounds
  static const Color background     = Color(0xFFF0F7F2); // soft mint white
  static const Color surface        = Color(0xFFFFFFFF); // pure white cards
  static const Color surfaceElevated= Color(0xFFE4F2E8); // light green tint

  // Accent greens
  static const Color accent         = Color(0xFF5BAD7F); // medium pastel green
  static const Color accentLight    = Color(0xFFB7DFC5); // pale green
  static const Color accentSoft     = Color(0xFFD6EFE0); // very soft green

  // Text
  static const Color textPrimary    = Color(0xFF1E3328); // deep forest green
  static const Color textSecondary  = Color(0xFF6A8F76); // muted sage

  // Semantic
  static const Color success        = Color(0xFF4CAF82); // fresh green
  static const Color warning        = Color(0xFFE8A045); // warm amber
  static const Color danger         = Color(0xFFD96B6B); // soft red

  // Borders
  static const Color cardBorder     = Color(0xFFCDE8D5); // light green border

  // Category palette (all pastel-green family)
  static const Color catClass       = Color(0xFF5BAD7F);
  static const Color catStudy       = Color(0xFF7DC4A0);
  static const Color catOrg         = Color(0xFFE8A045);
  static const Color catRest        = Color(0xFFA8D5BA);
  static const Color catOther       = Color(0xFF8FBFA0);
}