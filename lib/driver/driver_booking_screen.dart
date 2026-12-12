
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import '../services/booking_service.dart';

class DriverBookingScreen extends StatefulWidget {
  final Map<String, dynamic> station;

  const DriverBookingScreen({
    super.key,
    required this.station,
  });

  @override
  State<DriverBookingScreen> createState() =>
      _DriverBookingScreenState();
}

class _DriverBookingScreenState
    extends State<DriverBookingScreen> {
  String? vehicleId;
  int? charger;
  DateTime date = DateTime.now();
  TimeOfDay? time;
  int duration = 30;
  final BookingService _bookingService = BookingService();
  bool _isBooking = false;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get background => isDark
      ? const Color(0xFF070D19)
      : const Color(0xFFF0F5FC);

  Color get surface => isDark
      ? const Color(0xFF101C30)
      : Colors.white;

  Color get foreground => isDark
      ? const Color(0xFFF1F6FF)
      : const Color(0xFF10203A);

  Color get secondary => isDark
      ? const Color(0xFF8C9EBB)
      : const Color(0xFF60718B);

  Color get accent => isDark
      ? const Color(0xFF38D9FF)
      : const Color(0xFF3675FF);

  double get power =>
      (widget.station['power'] as num).toDouble();

  double get price =>
      (widget.station['price'] as num).toDouble();

  int get total =>
      (widget.station['chargers'] as num).toInt();

  int get available =>
      (widget.station['available'] as num).toInt();

  Widget section(String number, String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 26,
        bottom: 14,
      ),
      child: Row(
        children: [
          Text(
            number,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: foreground,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

 Widget panel(Widget child) {
  return Material(
    color: surface,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accent.withValues(alpha: 0.18),
        ),
      ),
      child: child,
    ),
  );
}

  Widget choice(
    String label,
    bool selected,
    VoidCallback? onTap,
  ) {
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.16)
          : surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 18,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? accent
                  : accent.withValues(alpha: 0.12),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: onTap == null
                  ? secondary
                  : selected
                      ? accent
                      : foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget stationCard() {
    return panel(
      Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/charging_station.png',
              width: 100,
              height: 110,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.station['name'].toString(),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.station['location'].toString(),
                  style: TextStyle(color: secondary),
                ),
                const SizedBox(height: 8),
                Text(
                  '$available chargers available now',
                  style: TextStyle(
                    color: available > 0
                        ? const Color(0xFF16A34A)
                        : secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$power kW · ${widget.station['connector']}',
                  style: TextStyle(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget vehicles(String uid) {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('vehicles')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return panel(
            const Text('Unable to load vehicles.'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return panel(
            const Text(
              'Add a vehicle in My Garage first.',
            ),
          );
        }

        final compatible = docs.where((doc) {
          return doc.data()['connector'] ==
              widget.station['connector'];
        }).toList();

        if (compatible.isEmpty) {
          return panel(
            const Text(
              'No compatible vehicles for this station.',
            ),
          );
        }

        String selected = compatible.first.id;

for (final doc in compatible) {
  if (doc.data()['isPrimary'] == true) {
    selected = doc.id;
    break;
  }
}

for (final doc in compatible) {
  if (doc.id == vehicleId) {
    selected = doc.id;
    break;
  }
}
        final vehicle = compatible.firstWhere(
          (doc) => doc.id == selected,
        ).data();

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            panel(
              Column(
                children: [
                  DropdownButton<String>(
                    value: selected,
                    isExpanded: true,
                    dropdownColor: surface,
                    underline: const SizedBox(),
                    iconEnabledColor: accent,
                    items: compatible.map((doc) {
                      final data = doc.data();

                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(
                          '${data['brand']} ${data['model']}',
                          style: TextStyle(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        vehicleId = value;
                      });
                    },
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Icon(
                        Icons.battery_charging_full,
                        color: accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${vehicle['batteryCapacity']} kWh'
                          ' · ${vehicle['connector']}',
                          style: TextStyle(
                            color: secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            section('02', 'Select charger'),
            Text(
              'Current charger status is simulated.',
              style: TextStyle(color: secondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(total, (index) {
                final number = index + 1;
                final enabled = number <= available;

                return choice(
                  'CH ${number.toString().padLeft(2, '0')}'
                  '\n${enabled ? 'Available' : 'Busy'}',
                  charger == number && enabled,
                  enabled
                      ? () {
                          setState(() {
                            charger = number;
                          });
                        }
                      : null,
                );
              }),
            ),
            section('03', 'Schedule your session'),
            scheduleCard(),
            section('04', 'Charging duration'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [30, 60, 90, 120].map((minutes) {
                return choice(
                  '$minutes min',
                  duration == minutes,
                  () {
                    setState(() {
                      duration = minutes;
                    });
                  },
                );
              }).toList(),
            ),
            section('05', 'Booking summary'),
            summaryCard(vehicle),
            const SizedBox(height: 22),
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: !_isBooking && charger != null &&
                        charger! <= available &&
                        time != null
                    ? () => reviewBooking(selected)
                    : null,
                icon: const Icon(
                  Icons.calendar_month_rounded,
                ),
                label: Text(
                  _isBooking ? 'Processing...' : 'Review Booking',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: isDark
                      ? background
                      : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> selectDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(
        now.year,
        now.month,
        now.day,
      ),
      lastDate: now.add(const Duration(days: 30)),
    );

    if (result != null && mounted) {
      setState(() {
        date = result;
        time = null;
      });
    }
  }

  Future<void> selectTime() async {
  final result = await showTimePicker(
    context: context,
    initialTime: time ?? TimeOfDay.now(),
  );

  if (result == null || !mounted) return;

  if (result.minute != 0 && result.minute != 30) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Please select a time ending in :00 or :30.',
        ),
      ),
    );
    return;
  }

  setState(() {
    time = result;
  });
}

  Widget scheduleCard() {
    return panel(
      Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.calendar_today_rounded,
              color: accent,
            ),
            title: Text(
              'Booking date',
              style: TextStyle(color: secondary),
            ),
            subtitle: Text(
              '${date.day}/${date.month}/${date.year}',
              style: TextStyle(
                color: foreground,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: accent,
            ),
            onTap: selectDate,
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.access_time_rounded,
              color: accent,
            ),
            title: Text(
              'Start time',
              style: TextStyle(color: secondary),
            ),
            subtitle: Text(
              time?.format(context) ?? 'Select time',
              style: TextStyle(
                color: foreground,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: accent,
            ),
            onTap: selectTime,
          ),
        ],
      ),
    );
  }

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: secondary),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryCard(Map<String, dynamic> vehicle) {
    final capacity =
        (vehicle['batteryCapacity'] as num?)
                ?.toDouble() ??
            0.0;

    final energy =
        (power * duration / 60)
            .clamp(0.0, capacity)
            .toDouble();

    final cost = energy * price;

    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          summaryRow('Duration', '$duration min'),
          summaryRow(
            'Estimated energy',
            '${energy.toStringAsFixed(2)} kWh',
          ),
          summaryRow(
            'Charging rate',
            '${price.toStringAsFixed(2)} SAR/kWh',
          ),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Estimated total',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${cost.toStringAsFixed(2)} SAR',
                style: TextStyle(
                  color: accent,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Estimated maximum only. Actual energy '
            'depends on battery level and charging speed.',
            style: TextStyle(
              color: secondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> reviewBooking(String selectedVehicleId) async {
    final selectedTime = time;
    final selectedCharger = charger;
    final selectedDuration = duration;
    if (_isBooking || selectedTime == null || selectedCharger == null) return;
    final start = DateTime(date.year, date.month, date.day,
        selectedTime.hour, selectedTime.minute);
    if (!start.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a future time.')),
      );
      return;
    }
    setState(() => _isBooking = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm your booking'),
          content: Text('${widget.station['name']}\nCharger $selectedCharger\n${start.toLocal()}\n$selectedDuration minutes'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm Booking')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final stationId = widget.station['id'];
      if (stationId is! String || stationId.isEmpty) {
        throw const BookingException('Missing station ID.');
      }
      final id = await _bookingService.createBooking(
        stationId: stationId,
        vehicleId: selectedVehicleId,
        charger: selectedCharger,
        start: start,
        duration: selectedDuration,
      );
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Booking Successful!'),
        content: Text('Booking reference: $id'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
      ));
      if (mounted) Navigator.pop(context);
    } on BookingException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } on FirebaseException catch (e) {
      debugPrint('Booking failed: ${e.code}: ${e.message}');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking failed: ${e.code}')));
    } catch (e) {
      debugPrint('Booking failed: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to complete booking.')));
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20, 14, 20, 30,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: foreground,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.bolt_rounded,
                      color: accent,
                      size: 30,
                    ),
                    Text(
                      'ChargeSpot',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () =>
                          ChargeSpotApp.of(context)
                              .toggleTheme(),
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Text(
                  'SMART CHARGING EXPERIENCE',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Book your\ncharging slot.',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 34,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 24),
                stationCard(),
                section('01', 'Select your vehicle'),
                if (user != null)
                  vehicles(user.uid)
                else
                  panel(
                    const Text('Please sign in first.'),
                  ),
                const SizedBox(height: 26),
                Text(
                  'DESIGNED FOR THE FUTURE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 10,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
