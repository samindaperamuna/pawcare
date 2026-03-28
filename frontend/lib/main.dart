import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/api/appointment_api.dart';
import 'core/api/pet_api.dart';
import 'core/api/vet_api.dart';
import 'core/auth/auth_service.dart';
import 'core/storage/token_storage.dart';
import 'providers/appointment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/pet_provider.dart';
import 'providers/vet_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/booking/booking_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/vets/vet_listing_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // ── Dependency wiring ───────────────────────────────────
  final storage     = TokenStorage();
  final apiClient   = ApiClient(storage);
  final authService = AuthService(apiClient, storage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService, storage)),
        ChangeNotifierProvider(create: (_) => PetProvider(PetApi(apiClient))),
        ChangeNotifierProvider(create: (_) => VetProvider(VetApi(apiClient))),
        ChangeNotifierProvider(create: (_) => AppointmentProvider(AppointmentApi(apiClient))),
      ],
      child: const PawCareApp(),
    ),
  );
}

class PawCareApp extends StatelessWidget {
  const PawCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // Auth guard: show login or main shell based on auth state
      home: Consumer<AuthProvider>(
        builder: (_, auth, __) => switch (auth.state) {
          AuthState.unknown         => const _SplashScreen(),
          AuthState.unauthenticated => const LoginScreen(),
          AuthState.authenticated   => const MainShell(),
        },
      ),
    );
  }
}

// ── Splash ──────────────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
              gradient: AppColors.orangeGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: AppColors.orange.withOpacity(.3),
                blurRadius: 24, offset: const Offset(0, 8))],
            ),
            child: const Center(child: Text('🐾', style: TextStyle(fontSize: 42))),
          ),
          const SizedBox(height: 20),
          Text('PawCare', style: GoogleFonts.nunito(
            fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.textDark)),
          const SizedBox(height: 24),
          const CircularProgressIndicator(color: AppColors.orange, strokeWidth: 2.5),
        ]),
      ),
    );
  }
}

// ── Main Shell with bottom nav ──────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  final _screens = const [
    HomeScreen(),
    VetListingScreen(),
    BookingScreen(),
    _ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.navBorder, width: 1.5)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04),
          blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded,        Icons.home_outlined,     'Home'),
              _navItem(1, Icons.medical_services_rounded, Icons.medical_services_outlined, 'Vets'),
              _navItem(2, Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'Book'),
              _navItem(3, Icons.person_rounded,      Icons.person_outlined,   'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData active, IconData inactive, String label) {
    final isSelected = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.orangeLight : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(isSelected ? active : inactive,
            color: isSelected ? AppColors.orange : AppColors.textLight,
            size: 22),
          const SizedBox(height: 3),
          Text(label, style: GoogleFonts.nunito(
            fontSize: 10, fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.orange : AppColors.textLight)),
        ]),
      ),
    );
  }
}

// ── Profile Tab ─────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text('Profile', style: GoogleFonts.nunito(
                fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textDark)),
              const SizedBox(height: 24),

              // Account info card
              _ProfileCard(
                icon: Icons.person_outline_rounded,
                title: 'Account',
                subtitle: 'Manage your details',
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Email, SMS, Push settings',
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy & Security',
                subtitle: 'Manage your data',
                onTap: () {},
              ),
              const Spacer(),

              // Logout
              GestureDetector(
                onTap: () => context.read<AuthProvider>().logout(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 18),
                    const SizedBox(width: 8),
                    Text('Sign Out', style: GoogleFonts.nunito(
                      fontSize: 14, fontWeight: FontWeight.w800,
                      color: Colors.red.shade400)),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              Center(child: Text('PawCare v2.0 · Powered by Spring Boot',
                style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textLight))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.orange.withOpacity(.06),
            blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.orangeLight,
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.orange, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.nunito(
              fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            Text(subtitle, style: GoogleFonts.nunito(
              fontSize: 11, color: AppColors.textLight)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 20),
        ]),
      ),
    );
  }
}
