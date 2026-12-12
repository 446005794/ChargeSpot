
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {

  final db = FirebaseFirestore.instance;

  final background = const Color(0xFF0A101C);
  final surface = const Color(0xFF111D30);
  final accent = const Color(0xFF32D5F5);

  int selectedPage = 0;

  final pages = [
    'Overview',
    'Stations',
    'Reservations',
    'Users',
    'Reports',
  ];

  final icons = [
    Icons.dashboard_outlined,
    Icons.ev_station,
    Icons.calendar_month,
    Icons.people_outline,
    Icons.bar_chart,
  ];

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 18),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget errorMessage(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Unable to load data.\n$error',
          style: const TextStyle(color: Colors.orange),
        ),
      ),
    );
  }

  Widget overview() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('stations').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorMessage(snapshot.error);
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final stations = snapshot.data!.docs;

        int chargers = 0;
        int available = 0;

        for (final station in stations) {
          final data = station.data();
          chargers += (data['chargers'] as num? ?? 0).toInt();
          available += (data['available'] as num? ?? 0).toInt();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'System Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Monitor your EV charging network',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount:
                    MediaQuery.sizeOf(context).width > 1000
                        ? 4
                        : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.25,
                children: [
                  statCard(
                    'Total Stations',
                    '${stations.length}',
                    Icons.ev_station,
                    accent,
                  ),
                  statCard(
                    'Total Chargers',
                    '$chargers',
                    Icons.bolt,
                    Colors.blueAccent,
                  ),
                  statCard(
                    'Available Chargers',
                    '$available',
                    Icons.check_circle_outline,
                    Colors.greenAccent,
                  ),
                  statCard(
                    'Unavailable Chargers',
                    '${chargers - available}',
                    Icons.warning_amber,
                    Colors.orangeAccent,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                'Station Availability',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...stations.map((station) {
                final data = station.data();
                final total =
                    (data['chargers'] as num? ?? 0).toDouble();
                final free =
                    (data['available'] as num? ?? 0).toDouble();

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data['name'] ?? 'Station'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: total > 0
                            ? (free / total).clamp(0.0, 1.0).toDouble()
                            : 0,
                        color: accent,
                        backgroundColor: Colors.white12,
                        minHeight: 8,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${free.toInt()} of ${total.toInt()} available',
                        style: const TextStyle(
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> editStation([
    QueryDocumentSnapshot<Map<String, dynamic>>? station,
  ]) async {
    final data = station?.data() ?? <String, dynamic>{};
    final adding = station == null;
    final controllers = <String, TextEditingController>{
      'name': TextEditingController(text: '${data['name'] ?? ''}'),
      'location': TextEditingController(text: '${data['location'] ?? ''}'),
      'price': TextEditingController(text: '${data['price'] ?? 1.5}'),
      'chargers': TextEditingController(text: '${data['chargers'] ?? 4}'),
      'available': TextEditingController(text: '${data['available'] ?? 4}'),
      'power': TextEditingController(text: '${data['power'] ?? 50}'),
      'distance': TextEditingController(text: '${data['distance'] ?? 0}'),
    };
    String connector = '${data['connector'] ?? 'CCS2'}';
    String? error;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          Widget field(String key, String label, {bool numeric = false}) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[key],
                keyboardType: numeric
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                decoration: InputDecoration(labelText: label),
              ),
            );
          }
          return AlertDialog(
            title: Text(adding ? 'Add Station' : 'Edit Station'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field('name', 'Station Name'),
                  field('location', 'Location'),
                  field('price', 'Price per kWh', numeric: true),
                  if (adding) field('chargers', 'Total Chargers', numeric: true),
                  field('available', 'Available Chargers', numeric: true),
                  if (adding) ...[
                    field('power', 'Power (kW)', numeric: true),
                    field('distance', 'Demo Distance (km)', numeric: true),
                    DropdownButton<String>(
                      value: connector,
                      isExpanded: true,
                      items: ['CCS2', 'Type 2', 'CHAdeMO'].map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                      ).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => connector = value);
                        }
                      },
                    ),
                  ],
                  if (error != null)
                    Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  String read(String key) => controllers[key]!.text.trim();
                  final price = double.tryParse(read('price'));
                  final total = int.tryParse(read('chargers'));
                  final available = int.tryParse(read('available'));
                  final power = double.tryParse(read('power'));
                  final distance = double.tryParse(read('distance'));
                  if (read('name').isEmpty || read('location').isEmpty ||
                      price == null || !price.isFinite || price < 0 ||
                      total == null || total < 1 || available == null ||
                      available < 0 || available > total ||
                      (adding && (power == null || !power.isFinite || power <= 0 ||
                        distance == null || !distance.isFinite || distance < 0))) {
                    setDialogState(() => error =
                        'Enter valid values. Available chargers must be between 0 and total chargers.');
                    return;
                  }
                  Navigator.pop(dialogContext, <String, dynamic>{
                    'name': read('name'),
                    'location': read('location'),
                    'price': price,
                    'available': available,
                    if (adding) ...{
                      'chargers': total,
                      'power': power,
                      'distance': distance,
                      'connector': connector,
                    },
                  });
                },
                child: Text(adding ? 'Add Station' : 'Save Changes'),
              ),
            ],
          );
        },
      ),
    );
    // Allow the dialog exit animation to finish before disposing controllers.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    for (final controller in controllers.values) {
      controller.dispose();
    }
    if (result == null || !mounted) return;
    try {
      if (station == null) {
        await db.collection('stations').add(result);
      } else {
        await station.reference.update(result);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(adding ? 'Station added successfully' : 'Station updated successfully'),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    }
  }

  Widget stationsPage() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('stations').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorMessage(snapshot.error);
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Manage Stations',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => editStation(),
              icon: const Icon(Icons.add),
              label: const Text('Add Station'),
            ),
            const SizedBox(height: 16),
            ...snapshot.data!.docs.map((station) {
              final data = station.data();

              return Card(
                color: surface,
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.ev_station,
                          color: accent,
                          size: 34,
                        ),
                        title: Text(
                          '${data['name']}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          '${data['location']}',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: IconButton(
                          onPressed: () => editStation(station),
                          icon: Icon(Icons.edit, color: accent),
                        ),
                      ),
                      const Divider(color: Colors.white12),
                      Text(
                        "Chargers: ${data['chargers']}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        "Available: ${data['available']}",
                        style: const TextStyle(color: Colors.greenAccent),
                      ),
                      Text(
                        "Connector: ${data['connector']}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        "Power: ${data['power']} kW",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        "Price: ${data['price']} SAR/kWh",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget reservationsPage() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collectionGroup('bookings').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorMessage(snapshot.error);
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final bookings = snapshot.data!.docs;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Reservation Monitoring',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Total reservations: ${bookings.length}',
              style: TextStyle(color: accent),
            ),
            const SizedBox(height: 16),
            ...bookings.map((booking) {
              final data = booking.data();
              final start = data['startTime'];

              return Card(
                color: surface,
                child: ListTile(
                  leading: Icon(
                    Icons.calendar_month,
                    color: accent,
                  ),
                  title: Text(
                    '${data['stationName'] ?? 'Reservation'}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    'Vehicle: ${data['vehicleName']}\n'
                    'Start: ${start is Timestamp ? start.toDate().toLocal() : '-'}\n'
                    'Payment: ${data['paymentStatus']}',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  trailing: Text(
                    '${data['status']}'.toUpperCase(),
                    style: TextStyle(color: accent),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget usersPage() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorMessage(snapshot.error);
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'System Users',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...snapshot.data!.docs.map((user) {
              final data = user.data();

              return Card(
                color: surface,
                child: ListTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: accent,
                  ),
                  title: Text(
                    '${data['fullName'] ?? 'User'}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: Text(
                    '${data['role']}'.toUpperCase(),
                    style: TextStyle(color: accent),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget reportsPage() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collectionGroup('bookings').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorMessage(snapshot.error);
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final bookings = snapshot.data!.docs;

        int completed = 0;
        int cancelled = 0;
        int paid = 0;
        double revenue = 0;

        for (final booking in bookings) {
          final data = booking.data();

          if (data['status'] == 'completed') {
            completed++;
          }

          if (data['status'] == 'cancelled') {
            cancelled++;
          }

          if (data['paymentStatus'] == 'paid') {
            paid++;
            revenue +=
                (data['actualCost'] as num? ?? 0).toDouble();
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Usage & Revenue Reports',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.5,
                children: [
                  statCard(
                    'Completed Sessions',
                    '$completed',
                    Icons.check_circle_outline,
                    Colors.greenAccent,
                  ),
                  statCard(
                    'Cancelled Reservations',
                    '$cancelled',
                    Icons.cancel_outlined,
                    Colors.redAccent,
                  ),
                  statCard(
                    'Paid Reservations',
                    '$paid',
                    Icons.payment,
                    accent,
                  ),
                  statCard(
                    'Recorded Demo Revenue',
                    '${revenue.toStringAsFixed(2)} SAR',
                    Icons.payments_outlined,
                    Colors.orangeAccent,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Revenue represents simulated payments only.',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget currentPage() {
    switch (selectedPage) {
      case 1:
        return stationsPage();
      case 2:
        return reservationsPage();
      case 3:
        return usersPage();
      case 4:
        return reportsPage();
      default:
        return overview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: surface,
        foregroundColor: Colors.white,
        title: const Text('ChargeSpot | Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            Container(
              width: 220,
              color: surface,
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Icon(
                    Icons.bolt,
                    color: accent,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'CONTROL CENTER',
                    style: TextStyle(
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ...List.generate(pages.length, (index) {
                    return ListTile(
                      selected: selectedPage == index,
                      selectedTileColor: accent.withValues(alpha: 0.12),
                      leading: Icon(
                        icons[index],
                        color: selectedPage == index
                            ? accent
                            : Colors.white54,
                      ),
                      title: Text(
                        pages[index],
                        style: TextStyle(
                          color: selectedPage == index
                              ? accent
                              : Colors.white70,
                        ),
                      ),
                      onTap: () {
                        setState(() => selectedPage = index);
                      },
                    );
                  }),
                ],
              ),
            ),
          Expanded(child: currentPage()),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: surface,
              selectedItemColor: accent,
              unselectedItemColor: Colors.white54,
              currentIndex: selectedPage,
              onTap: (index) {
                setState(() => selectedPage = index);
              },
              items: List.generate(
                pages.length,
                (index) => BottomNavigationBarItem(
                  icon: Icon(icons[index]),
                  label: pages[index],
                ),
              ),
            ),
    );
  }
}
