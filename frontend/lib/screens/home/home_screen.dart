import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pet_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../models/models.dart';
import '../../widgets/shared_widgets.dart';
import '../pets/pet_profile_screen.dart';
import '../booking/booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PetProvider>().loadPets();
      context.read<AppointmentProvider>().loadAppointments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: RefreshIndicator(
        color: AppColors.orange,
        onRefresh: () async {
          await context.read<PetProvider>().loadPets();
          await context.read<AppointmentProvider>().loadAppointments();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildStatCards(),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: 'My Pets', actionText: 'See all', onAction: () {}),
                    const SizedBox(height: 12),
                    _buildPetsRow(),
                    const SizedBox(height: 20),
                    SectionHeader(title: 'Services', actionText: 'See all', onAction: () {}),
                    const SizedBox(height: 12),
                    _buildServicesGrid(),
                    const SizedBox(height: 20),
                    SectionHeader(title: 'Next Appointment', actionText: 'All', onAction: () {}),
                    const SizedBox(height: 12),
                    _buildNextAppointment(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GradientHeader(
      height: 210,
      gradient: AppColors.orangeGradient,
      child: Stack(children: [
        Positioned(top: -30, right: -30,
          child: Container(width: 180, height: 180,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08)))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Good morning ☀️', style: GoogleFonts.nunito(
                    fontSize: 13, color: Colors.white.withOpacity(.85),
                    fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text('Hello! 👋', style: GoogleFonts.nunito(
                    fontSize: 22, color: Colors.white, fontWeight: FontWeight.w800)),
                ]),
                GestureDetector(
                  onTap: () => context.read<AuthProvider>().logout(),
                  child: Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(color: AppColors.yellow,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(.5), width: 2.5)),
                    child: const Center(child: Text('👤', style: TextStyle(fontSize: 22))),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(.30), width: 1.5)),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 10),
                  Text('Search vets, services…', style: GoogleFonts.nunito(
                    color: Colors.white.withOpacity(.85),
                    fontSize: 13, fontWeight: FontWeight.w500)),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildStatCards() {
    return Consumer2<PetProvider, AppointmentProvider>(
      builder: (_, pets, appts, __) {
        final stats = [
          ('🐾', '${pets.pets.length}', 'My Pets'),
          ('📅', '${appts.upcoming.length}', 'Upcoming'),
          ('💊', _dueTodayCount(pets.pets).toString(), 'Due Today'),
        ];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Transform.translate(
            offset: const Offset(0, -24),
            child: Row(
              children: List.generate(stats.length, (i) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
                  child: PawCard(
                    radius: 18,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    child: pets.loading
                      ? const Center(child: SizedBox(width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                      : Column(children: [
                          Text(stats[i].$1, style: const TextStyle(fontSize: 22)),
                          const SizedBox(height: 4),
                          Text(stats[i].$2, style: GoogleFonts.nunito(
                            fontSize: 20, fontWeight: FontWeight.w900,
                            color: AppColors.textDark)),
                          const SizedBox(height: 2),
                          Text(stats[i].$3, style: GoogleFonts.nunito(
                            fontSize: 10, fontWeight: FontWeight.w700,
                            color: AppColors.textLight),
                            textAlign: TextAlign.center),
                        ]),
                  ),
                ),
              )),
            ),
          ),
        );
      },
    );
  }

  int _dueTodayCount(List<Pet> pets) {
    return pets.expand((p) => p.vaccines)
        .where((v) => v.status == 'DUE_SOON').length;
  }

  Widget _buildPetsRow() {
    return Consumer<PetProvider>(builder: (_, provider, __) {
      if (provider.loading) {
        return const SizedBox(height: 60,
          child: Center(child: CircularProgressIndicator(color: AppColors.orange)));
      }
      if (provider.error != null) {
        return _errorTile(provider.error!, onRetry: provider.refresh);
      }
      final pets = provider.pets;
      final bgColors = [const Color(0xFFFFF8DC), const Color(0xFFFFE8F5), const Color(0xFFE8F4FF)];
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          ...List.generate(pets.length, (i) {
            final pet = pets[i];
            final isActive = i == 0;
            return GestureDetector(
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => PetProfileScreen(pet: pet))),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(right: i < pets.length - 1 ? 10 : 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.orangeLight : AppColors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: isActive ? Border.all(color: AppColors.orange, width: 2) : null,
                  boxShadow: isActive ? null : [BoxShadow(
                    color: AppColors.orange.withOpacity(.10),
                    blurRadius: 12, offset: const Offset(0, 4))]),
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: bgColors[i % bgColors.length],
                      shape: BoxShape.circle),
                    child: Center(child: Text(pet.displayEmoji,
                      style: const TextStyle(fontSize: 20)))),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(pet.name, style: GoogleFonts.nunito(
                      fontSize: 12, fontWeight: FontWeight.w800,
                      color: AppColors.textDark)),
                    Text(pet.displayBreed, style: GoogleFonts.nunito(
                      fontSize: 10, color: AppColors.textLight)),
                  ]),
                ]),
              ),
            );
          }),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppColors.orangeMid, width: 1.5)),
              child: Row(children: [
                Container(width: 28, height: 28,
                  decoration: const BoxDecoration(color: AppColors.orange,
                    shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: Colors.white, size: 16)),
                const SizedBox(width: 8),
                Text('Add', style: GoogleFonts.nunito(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.orange)),
              ]),
            ),
          ),
        ]),
      );
    });
  }

  Widget _buildServicesGrid() {
    const services = [
      '🩺 Checkup', '💉 Vaccines', '🦷 Dental', '✂️ Grooming',
      '🧪 Lab Tests', '🔬 X-Ray', '🏥 Surgery', '🛁 Spa',
    ];
    return GridView.count(
      crossAxisCount: 4, shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10,
      children: services.map((s) {
        final parts = s.split(' ');
        return PawCard(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          radius: 14,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(parts.first, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(parts.skip(1).join(' '), style: GoogleFonts.nunito(
              fontSize: 10, fontWeight: FontWeight.w700,
              color: AppColors.textMid), textAlign: TextAlign.center),
          ]),
        );
      }).toList(),
    );
  }

  Widget _buildNextAppointment() {
    return Consumer<AppointmentProvider>(builder: (_, provider, __) {
      if (provider.loading) {
        return const SizedBox(height: 80,
          child: Center(child: CircularProgressIndicator(color: AppColors.orange)));
      }
      if (provider.upcoming.isEmpty) {
        return GestureDetector(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const BookingScreen())),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.orangeLight,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.orangeMid, width: 1.5)),
            child: Row(children: [
              const Text('📅', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('No upcoming appointments', style: GoogleFonts.nunito(
                  fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text('Tap to book one now', style: GoogleFonts.nunito(
                  fontSize: 12, color: AppColors.orange)),
              ])),
            ]),
          ),
        );
      }
      final next = provider.upcoming.first;
      return GestureDetector(
        onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const BookingScreen())),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.bannerGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: AppColors.orange.withOpacity(.25),
              blurRadius: 20, offset: const Offset(0, 6))]),
          child: Row(children: [
            Container(width: 52, height: 52,
              decoration: BoxDecoration(color: Colors.white.withOpacity(.3),
                borderRadius: BorderRadius.circular(16)),
              child: Center(child: Text(next.petEmoji ?? '🐾',
                style: const TextStyle(fontSize: 26)))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(next.vetName, style: GoogleFonts.nunito(
                fontSize: 11, color: Colors.white.withOpacity(.85),
                fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${next.petName} – ${next.reason ?? 'Appointment'}',
                style: GoogleFonts.nunito(fontSize: 14, color: Colors.white,
                  fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('📅 ${next.displayDate}', style: GoogleFonts.nunito(
                fontSize: 11, color: Colors.white.withOpacity(.85))),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.white.withOpacity(.9),
                borderRadius: BorderRadius.circular(12)),
              child: Text('Soon', style: GoogleFonts.nunito(
                fontSize: 10, color: AppColors.orange, fontWeight: FontWeight.w800)),
            ),
          ]),
        ),
      );
    });
  }

  Widget _errorTile(String msg, {required VoidCallback onRetry}) =>
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(Icons.error_outline, color: Colors.red.shade400),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: GoogleFonts.nunito(
          fontSize: 12, color: Colors.red.shade700))),
        TextButton(onPressed: onRetry, child: Text('Retry',
          style: GoogleFonts.nunito(color: AppColors.orange))),
      ]),
    );
}
