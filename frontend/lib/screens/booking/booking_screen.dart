import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../theme/app_theme.dart';
import '../../providers/pet_provider.dart';
import '../../providers/vet_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../models/models.dart';
import '../../widgets/shared_widgets.dart';

class BookingScreen extends StatefulWidget {
  final Vet? vet;
  const BookingScreen({super.key, this.vet});
  @override State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int       _selectedPetIdx = 0;
  DateTime  _focusedDay   = DateTime.now();
  DateTime  _selectedDay  = DateTime.now();
  AvailableSlot? _selectedSlot;
  final _reasonCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.vet != null) {
        context.read<VetProvider>().loadSlots(widget.vet!.id, _selectedDay);
      }
    });
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _onDaySelected(DateTime selected, DateTime focused) {
    setState(() {
      _selectedDay = selected;
      _focusedDay  = focused;
      _selectedSlot = null;
    });
    if (widget.vet != null) {
      context.read<VetProvider>().loadSlots(widget.vet!.id, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vet = widget.vet;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(children: [
        _buildHeader(vet?.fullName ?? 'Select a Vet',
                     vet?.specialty ?? 'General Practice'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(children: [
              _buildPetSelector(),
              const SizedBox(height: 14),
              _buildCalendar(),
              const SizedBox(height: 14),
              _buildTimeSlots(),
              const SizedBox(height: 14),
              _buildReasonField(),
              const SizedBox(height: 20),
              _buildConfirmButton(),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildHeader(String vetName, String specialty) {
    return GradientHeader(
      height: 130,
      gradient: AppColors.yellowGradient,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
          child: Row(children: [
            PawBackButton(),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Book Appointment', style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textDark)),
              Text('$vetName · $specialty', style: GoogleFonts.nunito(
                fontSize: 11, color: AppColors.textMid)),
            ])),
          ]),
        ),
      ),
    );
  }

  Widget _buildPetSelector() {
    return Consumer<PetProvider>(builder: (_, provider, __) {
      final pets = provider.pets;
      if (pets.isEmpty) {
        return PawCard(padding: const EdgeInsets.all(14),
          child: Text('No pets found. Add a pet first.',
            style: GoogleFonts.nunito(color: AppColors.textLight)));
      }
      return PawCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Select Pet', style: GoogleFonts.nunito(
            fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(pets.length, (i) {
                final pet = pets[i];
                final isSelected = _selectedPetIdx == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPetIdx = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.only(right: i < pets.length - 1 ? 10 : 0),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.orange : AppColors.orangeLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.orange : AppColors.orangeMid)),
                    child: Row(children: [
                      Text(pet.displayEmoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(pet.name, style: GoogleFonts.nunito(
                        fontSize: 12, fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : AppColors.textDark)),
                    ]),
                  ),
                );
              }),
            ),
          ),
        ]),
      );
    });
  }

  Widget _buildCalendar() {
    return PawCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: TableCalendar(
        firstDay: DateTime.now(),
        lastDay: DateTime.now().add(const Duration(days: 90)),
        focusedDay: _focusedDay,
        selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
        onDaySelected: _onDaySelected,
        calendarFormat: CalendarFormat.month,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark),
          leftChevronIcon: const Icon(Icons.chevron_left, color: AppColors.orange, size: 20),
          rightChevronIcon: const Icon(Icons.chevron_right, color: AppColors.orange, size: 20),
        ),
        calendarStyle: CalendarStyle(
          selectedDecoration: const BoxDecoration(
            color: AppColors.orange, shape: BoxShape.circle),
          todayDecoration: BoxDecoration(
            color: AppColors.orangeLight,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.orange, width: 1.5)),
          todayTextStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w800, color: AppColors.orange),
          weekendTextStyle: GoogleFonts.nunito(color: AppColors.textLight),
          defaultTextStyle: GoogleFonts.nunito(color: AppColors.textDark),
        ),
      ),
    );
  }

  Widget _buildTimeSlots() {
    if (widget.vet == null) {
      return PawCard(padding: const EdgeInsets.all(14),
        child: Text('Select a vet to see available slots',
          style: GoogleFonts.nunito(color: AppColors.textLight)));
    }
    return Consumer<VetProvider>(builder: (_, provider, __) {
      return PawCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Available Slots', style: GoogleFonts.nunito(
            fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 10),
          if (provider.loadingSlots)
            const Center(child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(color: AppColors.orange, strokeWidth: 2)))
          else if (provider.slots.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(8),
              child: Text('No slots available for this day',
                style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 12))))
          else
            Wrap(
              spacing: 8, runSpacing: 8,
              children: provider.slots.map((slot) {
                final isSelected = _selectedSlot?.startTime == slot.startTime;
                final isAvailable = slot.available;
                return GestureDetector(
                  onTap: isAvailable ? () => setState(() => _selectedSlot = slot) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: !isAvailable
                        ? AppColors.navBorder
                        : isSelected
                          ? AppColors.orange
                          : AppColors.orangeLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.orange : AppColors.orangeMid)),
                    child: Text(slot.displayTime, style: GoogleFonts.nunito(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: !isAvailable
                        ? AppColors.textLight
                        : isSelected ? Colors.white : AppColors.textDark)),
                  ),
                );
              }).toList(),
            ),
        ]),
      );
    });
  }

  Widget _buildReasonField() {
    return PawCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Reason for visit', style: GoogleFonts.nunito(
          fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
        const SizedBox(height: 10),
        TextField(
          controller: _reasonCtrl,
          maxLines: 3,
          style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textDark),
          decoration: InputDecoration(
            hintText: 'Describe the reason for this appointment…',
            hintStyle: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 12),
            filled: true, fillColor: AppColors.cream,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.navBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.navBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ]),
    );
  }

  Widget _buildConfirmButton() {
    return Consumer<AppointmentProvider>(builder: (_, provider, __) {
      final canBook = widget.vet != null && _selectedSlot != null;
      return OrangeButton(
        label: provider.booking ? 'Booking…' : 'Confirm Appointment',
        onTap: canBook && !provider.booking ? () {
            _confirmBooking();
          } : null,
      );
    });
  }

  Future<void> _confirmBooking() async {
    final pets = context.read<PetProvider>().pets;
    if (pets.isEmpty || widget.vet == null || _selectedSlot == null) return;

    final pet = pets[_selectedPetIdx];
    final appt = await context.read<AppointmentProvider>().book(
      petId:       pet.id,
      vetId:       widget.vet!.id,
      scheduledAt: _selectedSlot!.startTime,
      reason:      _reasonCtrl.text.trim().isNotEmpty
                     ? _reasonCtrl.text.trim() : null,
    );

    if (!mounted) return;

    if (appt != null) {
      showDialog(context: context, builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎉', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('Appointment Booked!', style: GoogleFonts.nunito(
            fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textDark)),
          const SizedBox(height: 8),
          Text('${pet.name} with ${widget.vet!.fullName}',
            style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 13),
            textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('📅 ${appt.displayDate}',
            style: GoogleFonts.nunito(color: AppColors.orange, fontSize: 12,
              fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          OrangeButton(label: 'Done',
            onTap: () { Navigator.pop(context); Navigator.pop(context); }),
        ]),
      ));
    } else {
      final err = context.read<AppointmentProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(err ?? 'Booking failed',
          style: GoogleFonts.nunito()),
        backgroundColor: Colors.red.shade400,
      ));
    }
  }
}
