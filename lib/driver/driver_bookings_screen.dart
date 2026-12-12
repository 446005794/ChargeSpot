
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/booking_service.dart';
import '../main.dart';

class DriverBookingsScreen extends StatefulWidget {
  const DriverBookingsScreen({super.key});

  @override
  State<DriverBookingsScreen> createState() =>
      _DriverBookingsScreenState();
}

class _DriverBookingsScreenState
    extends State<DriverBookingsScreen> {

  final BookingService _service = BookingService();
  final Set<String> _busy = {};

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

  String formatDate(dynamic value) {
    if (value is! Timestamp) return '-';

    final date = value.toDate().toLocal();
    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute =
        date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day}/${date.month}/${date.year}'
        ' • $hour:$minute $period';
  }

  Future<void> cancelBooking(String bookingId) async {
    if (_busy.contains(bookingId)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Your reservation will be cancelled and '
          'the reserved charging slots will be released.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Confirm Cancellation',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (!mounted ||
        confirmed != true ||
        _busy.contains(bookingId)) {
      return;
    }

    setState(() => _busy.add(bookingId));

    try {
      await _service.cancelBooking(bookingId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Booking cancelled successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      debugPrint('Cancellation failed: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to cancel booking. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy.remove(bookingId));
      }
    }
  }

Future<void> modifyBooking(String bookingId) async {
  if (_busy.contains(bookingId)) return;

  final now = DateTime.now();

  final date = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(now.year, now.month, now.day),
    lastDate: now.add(const Duration(days: 30)),
  );

  if (date == null || !mounted) return;

  final time = await showTimePicker(
    context: context,
    initialTime: const TimeOfDay(hour: 10, minute: 0),
  );

  if (time == null || !mounted) return;

  final newStart = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );

  if ((time.minute != 0 && time.minute != 30) ||
      !newStart.isAfter(DateTime.now())) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Select a future time ending in :00 or :30.',
        ),
      ),
    );
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Modify Booking?'),
      content: Text(
        'New date: ${date.day}/${date.month}/${date.year}\n'
        'New time: ${time.format(context)}\n\n'
        'Your original reservation will be replaced '
        'only if the new time is available.',
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, false),
          child: const Text('Back'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, true),
          child: const Text('Confirm Modification'),
        ),
      ],
    ),
  );

  if (!mounted ||
      confirmed != true ||
      _busy.contains(bookingId)) {
    return;
  }

  setState(() => _busy.add(bookingId));

  try {
    await _service.modifyBooking(bookingId, newStart);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking modified successfully!'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Modification failed: $e'),
      ),
    );
  } finally {
    if (mounted) {
      setState(() => _busy.remove(bookingId));
    }
  }
}

Future<void> checkIn(String bookingId) async {
  if (_busy.contains(bookingId)) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Confirm Arrival'),
      content: const Text(
        'Have you arrived at the charging station?',
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, false),
          child: const Text('Back'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, true),
          child: const Text('Confirm Check-in'),
        ),
      ],
    ),
  );

  if (!mounted ||
    confirmed != true ||
    _busy.contains(bookingId)) {
  return;
}
  setState(() => _busy.add(bookingId));

  try {
    await _service.checkIn(bookingId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Check-in successful!'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Check-in failed: $e')),
    );
  } finally {
    if (mounted) {
      setState(() => _busy.remove(bookingId));
    }
  }
}

  Future<void> sessionAction(String bookingId, String title,
      String message, Future<void> Function(String) action) async {
    if (_busy.contains(bookingId)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title), content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy.contains(bookingId)) return;
    setState(() => _busy.add(bookingId));
    try {
      await action(bookingId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title successful.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy.remove(bookingId));
    }
  }

  Widget infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: secondary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: secondary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showDetails(
    String bookingId,
    Map<String, dynamic> data,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Booking Details'),
        content: SingleChildScrollView(
          child: Text(
            'Reference: $bookingId\n\n'
            'Station: ${data['stationName']}\n'
            'Vehicle: ${data['vehicleName']}\n'
            'Charger: ${data['chargerNumber']}\n'
            'Start: ${formatDate(data['startTime'])}\n'
            'End: ${formatDate(data['endTime'])}\n'
            'Duration: ${data['duration']} min\n'
            'Energy: ${data['estimatedEnergy']} kWh\n'
            'Estimated cost: ${data['estimatedCost']} SAR\n'
            'Status: ${data['status']}\n'
            'Payment: ${data['paymentStatus']}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget bookingCard(
    String bookingId,
    Map<String, dynamic> data,
  ) {
    final status =
        data['status']?.toString() ?? 'unknown';

    final start = data['startTime'];

    final canCancel =
        status == 'confirmed' &&
        data['paymentStatus'] == 'pending' &&
        start is Timestamp &&
        start.toDate().isAfter(DateTime.now());

    final busy = _busy.contains(bookingId);

    final statusColor = status == 'cancelled'
        ? Colors.redAccent
        : status == 'confirmed'
            ? const Color(0xFF22C55E)
            : accent;

    final cost =
        (data['estimatedCost'] as num?)
            ?.toDouble() ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accent.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.ev_station_rounded,
                  color: accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data['stationName']}',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${data['stationLocation']}',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),

          infoRow(
            Icons.directions_car_rounded,
            '${data['vehicleName']}',
          ),

          infoRow(
            Icons.electrical_services_rounded,
            'Charger ${data['chargerNumber']}'
            ' • ${data['connector']}',
          ),

          infoRow(
            Icons.calendar_today_rounded,
            formatDate(start),
          ),

          infoRow(
            Icons.schedule_rounded,
            '${data['duration']} minutes',
          ),

          const Divider(),
          const SizedBox(height: 10),

          Row(
            children: [
              Text(
                'Estimated cost',
                style: TextStyle(color: secondary),
              ),
              const Spacer(),
              Text(
                '${cost.toStringAsFixed(2)} SAR',
                style: TextStyle(
                  color: accent,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(
                Icons.receipt_long_rounded,
              ),
              label: const Text('View Details'),
              onPressed: () =>
                  showDetails(bookingId, data),
            ),
          ),


if (canCancel &&
    [30, 60].contains(data['duration'])) ...[
  const SizedBox(height: 10),
  SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      icon: const Icon(Icons.edit_calendar_rounded),
      label: const Text('Modify Booking'),
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: background,
      ),
      onPressed: busy
          ? null
          : () => modifyBooking(bookingId),
    ),
  ),
],

if (canCancel) ...[
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.cancel_outlined),
                label: Text(
                  busy
                      ? 'Cancelling...'
                      : 'Cancel Booking',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(
                    color: Colors.redAccent,
                  ),
                ),
                onPressed: busy
                    ? null
                    : () => cancelBooking(bookingId),
              ),
            ),
          ],

if (status == 'confirmed' &&
    data['paymentStatus'] == 'pending') ...[
  const SizedBox(height: 12),

  SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      icon: const Icon(Icons.location_on_rounded),
      label: const Text('Check In Now'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF22C55E),
        foregroundColor: Colors.white,
      ),
      onPressed: busy
          ? null
          : () => checkIn(bookingId),
    ),
  ),
],

if (status == 'checked_in') ...[
  const SizedBox(height: 12),

  Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF22C55E)
          .withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Column(
      children: [
        Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF22C55E),
          size: 36,
        ),
        SizedBox(height: 8),
        Text(
          'Check-in successful',
          style: TextStyle(
            color: Color(0xFF22C55E),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 5),
        Text('Ready to start charging'),
      ],
    ),
  ),
],

          if (status == 'checked_in') ...[
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              icon: const Icon(Icons.electric_bolt_rounded),
              label: const Text('Start Charging'),
              onPressed: busy ? null : () => sessionAction(bookingId, 'Start Charging', 'Start a simulated charging session?', _service.startCharging),
            )),
          ],
          if (status == 'charging') ...[
            const SizedBox(height: 12),
            const Text('Simulated charging session active'),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End Charging'),
              onPressed: busy ? null : () => sessionAction(bookingId, 'End Charging', 'End the demo session? The reserved estimated cost will be charged in the simulation.', _service.endCharging),
            )),
          ],
          if (status == 'completed' && data['paymentStatus'] == 'pending') ...[
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              icon: const Icon(Icons.credit_card),
              label: const Text('Pay Now (Demo)'),
              onPressed: busy ? null : () => sessionAction(bookingId, 'Demo Payment', 'Confirm simulated payment of ${cost.toStringAsFixed(2)} SAR using your primary demo method. No real money is charged.', _service.payBooking),
            )),
          ],
          if (status == 'completed' && data['paymentStatus'] == 'paid') ...[
            const SizedBox(height: 12),
            const Text('Payment confirmed (Demo)', style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold)),
            Text('Receipt: $bookingId'),
            Text('Paid: ${cost.toStringAsFixed(2)} SAR (simulated)'),
            Text('Date: ${formatDate(data['paidAt'])}'),
          ],

          if (status == 'cancelled')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Reservation cancelled. Slots released.',
                style: TextStyle(
                  color: secondary,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('Please sign in first.'),
      );
    }

    return ColoredBox(
      color: background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 850,
          ),
          child: StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('bookings')
                .orderBy(
                  'startTime',
                  descending: true,
                )
                .snapshots(),
            builder: (context, snapshot) {

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Unable to load bookings.'),
                );
              }

              if (!snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    color: accent,
                  ),
                );
              }

              final bookings = snapshot.data!.docs;

              final upcoming = bookings.where((doc) {
                final data = doc.data();
                final start = data['startTime'];

                return data['status'] == 'confirmed'
                    && start is Timestamp
                    && start.toDate().isAfter(
                      DateTime.now(),
                    );
              }).length;

              final cancelled = bookings.where(
                (doc) =>
                    doc.data()['status'] == 'cancelled',
              ).length;

              return ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.electric_bolt_rounded,
                        color: accent,
                        size: 30,
                      ),
                      Text(
                        'ChargeSpot',
                        style: TextStyle(
                          color: foreground,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () =>
                            ChargeSpotApp.of(context)
                                .toggleTheme(),
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: accent,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'MY BOOKINGS',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Your reservations',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Manage your charging reservations.',
                    style: TextStyle(color: secondary),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF102B50),
                          Color(0xFF081426),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: statItem(
                                'UPCOMING',
                                upcoming,
                                const Color(0xFF38D9FF),
                              ),
                            ),
                            Expanded(
                              child: statItem(
                                'CANCELLED',
                                cancelled,
                                Colors.redAccent,
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: Color(0xFF38D9FF),
                              size: 50,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'All reservations',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (bookings.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_busy_rounded,
                            color: accent,
                            size: 60,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No bookings yet',
                            style: TextStyle(
                              color: foreground,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Reserve a charging slot to get started.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: secondary),
                          ),
                        ],
                      ),
                    ),

                  ...bookings.map(
                    (doc) => bookingCard(
                      doc.id,
                      doc.data(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget statItem(
    String label,
    int value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF8C9EBB),
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontSize: 38,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
