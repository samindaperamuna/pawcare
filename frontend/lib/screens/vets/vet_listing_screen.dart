import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/vet_provider.dart';
import '../../models/models.dart';
import '../../widgets/shared_widgets.dart';
import '../booking/booking_screen.dart';

class VetListingScreen extends StatefulWidget {
  const VetListingScreen({super.key});
  @override State<VetListingScreen> createState() => _VetListingScreenState();
}

class _VetListingScreenState extends State<VetListingScreen> {
  String _selectedFilter = 'All Vets';
  final _filters = ['All Vets', 'General', 'Dermatology', 'Surgery', 'Dental'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
      context.read<VetProvider>().loadVets());
  }

  void _applyFilter(String filter) {
    setState(() => _selectedFilter = filter);
    final specialty = filter == 'All Vets' ? null : filter;
    context.read<VetProvider>().loadVets(specialty: specialty);
  }

  Color _availColor(String availability) => switch (availability) {
    'AVAILABLE'   => AppColors.green,
    'UNAVAILABLE' => AppColors.orange,
    _             => AppColors.yellow,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(children: [
        _buildTopBar(),
        Expanded(
          child: Consumer<VetProvider>(builder: (_, provider, __) {
            if (provider.loading) {
              return const Center(child: CircularProgressIndicator(color: AppColors.orange));
            }
            if (provider.error != null) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('😿', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(provider.error!, style: GoogleFonts.nunito(color: AppColors.textLight)),
                const SizedBox(height: 16),
                OrangeButton(label: 'Retry', onTap: () => provider.loadVets()),
              ]));
            }
            if (provider.vets.isEmpty) {
              return Center(child: Text('No vets found',
                style: GoogleFonts.nunito(color: AppColors.textLight)));
            }
            return RefreshIndicator(
              color: AppColors.orange,
              onRefresh: () => provider.loadVets(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                itemCount: provider.vets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) => _buildVetCard(ctx, provider.vets[i]),
              ),
            );
          }),
        ),
      ]),
    );
  }

  Widget _buildTopBar() {
    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Row(children: [
              PawBackButton(bgColor: AppColors.orangeLight, iconColor: AppColors.orange),
              const SizedBox(width: 12),
              Text('Our Veterinarians', style: GoogleFonts.nunito(
                fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            ]),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 18, bottom: 14),
            child: Row(
              children: _filters.map((f) {
                final isSelected = _selectedFilter == f;
                return GestureDetector(
                  onTap: () => _applyFilter(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.orange : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.orange : AppColors.navBorder)),
                    child: Text(f, style: GoogleFonts.nunito(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textMid)),
                  ),
                );
              }).toList(),
            ),
          ),
          Container(height: 1.5, color: AppColors.navBorder),
        ]),
      ),
    );
  }

  Widget _buildVetCard(BuildContext context, Vet vet) {
    return PawCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 58, height: 58,
          decoration: BoxDecoration(color: AppColors.orangeLight,
            borderRadius: BorderRadius.circular(18)),
          child: Center(child: Text(vet.emoji, style: const TextStyle(fontSize: 28)))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(vet.fullName, style: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text(vet.specialty ?? 'General Practice', style: GoogleFonts.nunito(
            fontSize: 11, color: AppColors.textLight)),
          const SizedBox(height: 6),
          Row(children: [
            Container(width: 7, height: 7,
              decoration: BoxDecoration(color: _availColor(vet.availability),
                shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(vet.displayAvailability, style: GoogleFonts.nunito(
              fontSize: 11, fontWeight: FontWeight.w600,
              color: _availColor(vet.availability))),
            const SizedBox(width: 10),
            Text('⭐ ${vet.rating?.toStringAsFixed(1) ?? '—'}',
              style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textLight)),
            const SizedBox(width: 6),
            Text('· ${vet.experienceYears} yrs', style: GoogleFonts.nunito(
              fontSize: 11, color: AppColors.textLight)),
          ]),
        ])),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => BookingScreen(vet: vet))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: vet.isAvailable ? AppColors.orangeGradient : null,
              color: vet.isAvailable ? null : AppColors.navBorder,
              borderRadius: BorderRadius.circular(12)),
            child: Text('Book', style: GoogleFonts.nunito(
              fontSize: 12, fontWeight: FontWeight.w800,
              color: vet.isAvailable ? Colors.white : AppColors.textLight)),
          ),
        ),
      ]),
    );
  }
}
