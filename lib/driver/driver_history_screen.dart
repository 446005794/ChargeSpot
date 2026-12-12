import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverHistoryScreen extends StatelessWidget {
  const DriverHistoryScreen({super.key});

  String date(Object? value) {
    if (value is! Timestamp) return 'Not recorded';
    final d = value.toDate().toLocal();
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${pad(d.month)}-${pad(d.day)}  ${pad(d.hour)}:${pad(d.minute)}';
  }

  num? cost(Map<String, dynamic> d) {
    final v = d['finalCost'] ?? d['actualCost'];
    return v is num && v.isFinite && v >= 0 ? v : null;
  }

  String money(num? v) => v == null ? 'Not recorded' : '${v.toStringAsFixed(2)} SAR';

  int sortTime(Map<String, dynamic> d) {
    final v = d['sessionEndedAt'] ?? d['startTime'];
    return v is Timestamp ? v.millisecondsSinceEpoch : 0;
  }

  String elapsed(Map<String, dynamic> d) {
    final a = d['sessionStartedAt'];
    final b = d['sessionEndedAt'];
    if (a is Timestamp && b is Timestamp) {
      final seconds = b.toDate().difference(a.toDate()).inSeconds;
      if (seconds >= 0) return '${seconds ~/ 60} min ${seconds % 60} sec';
    }
    return 'Not recorded';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Please sign in.'));
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? const Color(0xFF38D9FF) : const Color(0xFF3675FF);
    final surface = dark ? const Color(0xFF101C30) : Colors.white;
    Widget panel(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: accent.withValues(alpha: 0.2))),
      child: child,
    );
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('bookings').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Unable to load charging history.'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final sessions = snapshot.data!.docs.where((doc) => doc.data()['status'] == 'completed').toList()
          ..sort((a,b) => sortTime(b.data()).compareTo(sortTime(a.data())));
        final paid = sessions.where((doc) => doc.data()['paymentStatus'] == 'paid').toList();
        final total = paid.fold<num>(0, (runningTotal, doc) => runningTotal + (cost(doc.data()) ?? 0));
        final missing = paid.any((doc) => cost(doc.data()) == null);
        return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Text('Charging History', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: accent)),
            const SizedBox(height: 8),
            const Text('Your completed charging sessions'),
            const SizedBox(height: 24),
            panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.bolt, color: accent, size: 32),
              Text('${sessions.length} completed sessions', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Recorded demo payments: ${money(total)}'),
              if (missing) const Text('Some payment amounts are not recorded.'),
              Text('${paid.length} paid sessions'),
            ])),
            if (sessions.isEmpty) panel(const Column(children: [Icon(Icons.history, size: 48), SizedBox(height: 12), Text('No completed sessions yet.'), Text('Finish a charging session to see it here.')])),
            ...sessions.map((doc) {
              final d = doc.data();
              final isPaid = d['paymentStatus'] == 'paid';
              return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Icon(Icons.ev_station, color: accent), const SizedBox(width: 10), Expanded(child: Text('${d['stationName'] ?? 'Station'}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)))]),
                const SizedBox(height: 10),
                Text('${d['vehicleName'] ?? 'Vehicle'}'),
                Text(date(d['sessionEndedAt'] ?? d['startTime'])),
                const SizedBox(height: 10),
                Text(money(cost(d)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(isPaid ? 'PAID' : 'PENDING', style: TextStyle(color: isPaid ? (dark ? Colors.greenAccent : Colors.green) : (dark ? Colors.orangeAccent : Colors.deepOrange), fontWeight: FontWeight.bold)),
                ExpansionTile(title: const Text('Session details'), children: [
                  ListTile(title: const Text('Booking reference'), subtitle: Text(doc.id)),
                  ListTile(title: const Text('Location'), subtitle: Text('${d['stationLocation'] ?? '-'}')),
                  ListTile(title: const Text('Started'), subtitle: Text(date(d['sessionStartedAt']))),
                  ListTile(title: const Text('Ended'), subtitle: Text(date(d['sessionEndedAt']))),
                  ListTile(title: const Text('Elapsed session time'), subtitle: Text(elapsed(d))),
                  ListTile(title: const Text('Reserved duration'), subtitle: Text('${d['duration'] ?? '-'} min')),
                  ListTile(title: const Text('Estimated energy (demo)'), subtitle: Text('${d['estimatedEnergy'] ?? '-'} kWh')),
                  if (isPaid) ListTile(title: const Text('Paid at'), subtitle: Text(date(d['paidAt']))),
                ]),
              ]));
            }),
          ],
        )));
      },
    );
  }
}
