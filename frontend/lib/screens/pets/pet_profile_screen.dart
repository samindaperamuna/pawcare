import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_theme.dart';
import '../../providers/pet_provider.dart';
import '../../models/models.dart';
import '../../widgets/shared_widgets.dart';

class PetProfileScreen extends StatefulWidget {
  final Pet pet;
  const PetProfileScreen({super.key, required this.pet});
  @override State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
      context.read<PetProvider>().loadWeightHistory(widget.pet));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SingleChildScrollView(
        child: Column(children: [
          _buildHero(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Column(children: [
              _buildBasicInfo(),
              const SizedBox(height: 12),
              _buildWeightChart(),
              const SizedBox(height: 12),
              _buildVaccinationRecord(),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.profileGradient),
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Positioned(bottom: -40, left: -40,
            child: Container(width: 160, height: 160,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: Colors.white.withOpacity(.09)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 52),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                PawBackButton(),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(.2),
                    borderRadius: BorderRadius.circular(12)),
                  child: Text('Edit', style: GoogleFonts.nunito(
                    fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(.4), width: 2.5)),
                  child: Center(child: Text(widget.pet.displayEmoji,
                    style: const TextStyle(fontSize: 36)))),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.pet.name, style: GoogleFonts.nunito(
                    fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(widget.pet.displayBreed, style: GoogleFonts.nunito(
                    fontSize: 13, color: Colors.white.withOpacity(.85))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(.2),
                      borderRadius: BorderRadius.circular(10)),
                    child: Text(widget.pet.species, style: GoogleFonts.nunito(
                      fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildBasicInfo() {
    final pet = widget.pet;
    final fields = [
      ('Gender', pet.gender ?? '—'),
      ('DOB', pet.dob ?? '—'),
      ('Weight', pet.weightKg != null ? '${pet.weightKg} kg' : '—'),
      ('Blood Type', pet.bloodType ?? '—'),
      ('Microchip', pet.microchip ?? '—'),
      ('Insurance', pet.insurance ?? '—'),
      ('Neutered', pet.neutered ? 'Yes ✅' : 'No'),
    ];
    return Transform.translate(
      offset: const Offset(0, -28),
      child: PawCard(padding: const EdgeInsets.all(18), child: Column(children: [
        ...fields.map((f) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Text(f.$1, style: GoogleFonts.nunito(
              fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(f.$2, style: GoogleFonts.nunito(
              fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.w700)),
          ]),
        )),
      ])),
    );
  }

  Widget _buildWeightChart() {
    return Consumer<PetProvider>(builder: (_, provider, __) {
      final entries = widget.pet.weightHistory;
      return PawCard(padding: const EdgeInsets.all(18), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weight History', style: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(16),
              child: Text('No weight entries yet', style: GoogleFonts.nunito(
                color: AppColors.textLight))))
          else
            SizedBox(height: 120, child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true, reservedSize: 22,
                    getTitlesWidget: (v, _) {
                      final i = v.toInt();
                      if (i < 0 || i >= entries.length) return const SizedBox();
                      return Text(entries[i].shortMonth,
                        style: GoogleFonts.nunito(fontSize: 9, color: AppColors.textLight));
                    },
                  )),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                barGroups: List.generate(entries.length, (i) {
                  final isLast = i == entries.length - 1;
                  return BarChartGroupData(x: i, barRods: [
                    BarChartRodData(
                      toY: entries[i].weightKg,
                      width: 14, borderRadius: BorderRadius.circular(6),
                      color: isLast ? AppColors.orange : AppColors.orangeLight,
                    ),
                  ]);
                }),
              ),
            )),
        ],
      ));
    });
  }

  Widget _buildVaccinationRecord() {
    final vaccines = widget.pet.vaccines;
    return PawCard(padding: const EdgeInsets.all(18), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Vaccination Record', style: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
        const SizedBox(height: 12),
        if (vaccines.isEmpty)
          Center(child: Text('No vaccine records', style: GoogleFonts.nunito(
            color: AppColors.textLight)))
        else
          ...vaccines.map((v) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Text(v.statusIcon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.vaccineName, style: GoogleFonts.nunito(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                Text(v.dateLabel, style: GoogleFonts.nunito(
                  fontSize: 11, color: AppColors.textLight)),
              ])),
              _vaccineStatusBadge(v.status),
            ]),
          )),
      ],
    ));
  }

  Widget _vaccineStatusBadge(String status) {
    final (label, color) = switch (status) {
      'DONE'     => ('Done',     AppColors.green),
      'DUE_SOON' => ('Due Soon', AppColors.orange),
      'OVERDUE'  => ('Overdue',  Colors.red),
      _          => ('Upcoming', AppColors.yellow),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: GoogleFonts.nunito(
        fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
