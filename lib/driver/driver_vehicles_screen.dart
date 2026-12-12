
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';

class DriverVehiclesScreen extends StatefulWidget {
  const DriverVehiclesScreen({super.key});

  @override
  State<DriverVehiclesScreen> createState() =>
      _DriverVehiclesScreenState();
}

class _DriverVehiclesScreenState
    extends State<DriverVehiclesScreen> {
  static const neon = Color(0xFF38D9FF);
  static const blue = Color(0xFF3675FF);

  final PageController _pageController = PageController();

  int _selectedIndex = 0;
  bool _busy = false;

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
      ? const Color(0xFF91AACD)
      : const Color(0xFF60718B);

  Color get accent => isDark ? neon : blue;

  CollectionReference<Map<String, dynamic>> get vehicles =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('vehicles');

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _execute(
    Future<void> Function() action,
    String success,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await action();
      _message(success);
    } catch (_) {
      _message('Unable to save changes. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _vehicleForm({
    DocumentSnapshot<Map<String, dynamic>>? document,
  }) async {
    if (_busy) return;

    final old = document?.data() ?? {};

    final formKey = GlobalKey<FormState>();

    String brand = old['brand']?.toString() ?? '';
    String model = old['model']?.toString() ?? '';
    String year = old['year']?.toString() ?? '';
    String capacity =
        old['batteryCapacity']?.toString() ?? '';

    final connectors = [
      'CCS2',
      'CCS1',
      'Type 2',
      'CHAdeMO',
      'NACS',
      'GB/T',
    ];

    String connector =
        old['connector']?.toString() ?? 'CCS2';

    if (!connectors.contains(connector)) {
      connector = 'CCS2';
    }

    final result = await showModalBottomSheet<
        Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  20,
                  24,
                  MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 45,
                          height: 4,
                          decoration: BoxDecoration(
                            color: secondary,
                            borderRadius:
                                BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Icon(
                        Icons.electric_car,
                        color: accent,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        document == null
                            ? 'Expand your garage'
                            : 'Customize vehicle',
                        style: TextStyle(
                          color: foreground,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your electric vehicle details.',
                        style: TextStyle(color: secondary),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        initialValue: brand,
                        decoration: _decoration(
                          'Manufacturer',
                          Icons.directions_car_outlined,
                          'e.g. Tesla',
                        ),
                        onSaved: (v) => brand = v!.trim(),
                        validator: _required,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: model,
                        decoration: _decoration(
                          'Model',
                          Icons.drive_eta_outlined,
                          'e.g. Model 3',
                        ),
                        onSaved: (v) => model = v!.trim(),
                        validator: _required,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: year,
                        keyboardType: TextInputType.number,
                        decoration: _decoration(
                          'Model Year',
                          Icons.calendar_today_outlined,
                          'e.g. 2025',
                        ),
                        onSaved: (v) => year = v!.trim(),
                        validator: (v) {
                          final number =
                              int.tryParse(v?.trim() ?? '');

                          if (number == null ||
                              number < 1990 ||
                              number >
                                  DateTime.now().year + 1) {
                            return 'Enter a valid model year';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: capacity,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _decoration(
                          'Battery Capacity (kWh)',
                          Icons.battery_charging_full,
                          'e.g. 75',
                        ),
                        onSaved: (v) =>
                            capacity = v!.trim(),
                        validator: (v) {
                          final number =
                              double.tryParse(v?.trim() ?? '');

                          if (number == null ||
                              !number.isFinite ||
                              number <= 0 ||
                              number > 1000) {
                            return 'Enter a valid capacity';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      InputDecorator(
                        decoration: _decoration(
                          'Charging Connector',
                          Icons.electrical_services,
                          '',
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: connector,
                            isExpanded: true,
                            dropdownColor: surface,
                            items: connectors.map((item) {
                              return DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                updateSheet(() {
                                  connector = value;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: isDark
                                ? background
                                : Colors.white,
                          ),
                          onPressed: () {
                            if (!formKey.currentState!
                                .validate()) {
                              return;
                            }

                            formKey.currentState!.save();

                            Navigator.pop(sheetContext, {
                              'brand': brand,
                              'model': model,
                              'year': int.parse(year),
                              'batteryCapacity':
                                  double.parse(capacity),
                              'connector': connector,
                            });
                          },
                          icon: const Icon(Icons.check),
                          label: Text(
                            document == null
                                ? 'Add Vehicle'
                                : 'Save Changes',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    await _execute(() async {
      if (document == null) {
        final existing = await vehicles.limit(1).get();

        await vehicles.add({
          ...result,
          'isPrimary': existing.docs.isEmpty,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await document.reference.update({
          ...result,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }, document == null
        ? 'Vehicle added successfully.'
        : 'Vehicle updated successfully.');
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
    String hint,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: accent),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Future<void> _setPrimary(
    DocumentSnapshot<Map<String, dynamic>> selected,
  ) async {
    await _execute(() async {
      final all = await vehicles.get();

      final batch = FirebaseFirestore.instance.batch();

      for (final doc in all.docs) {
        batch.update(doc.reference, {
          'isPrimary': doc.id == selected.id,
        });
      }

      await batch.commit();
    }, 'Primary vehicle updated.');
  }

  Future<void> _removeVehicle(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text('Remove vehicle?'),
          content: const Text(
            'This vehicle will be removed from your garage.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    await _execute(() async {
      final all = await vehicles.get();

      final remaining = all.docs
          .where((doc) => doc.id != document.id)
          .toList();

      final batch = FirebaseFirestore.instance.batch();

      batch.delete(document.reference);

      if (document.data()?['isPrimary'] == true &&
          remaining.isNotEmpty) {
        for (int i = 0; i < remaining.length; i++) {
          batch.update(remaining[i].reference, {
            'isPrimary': i == 0,
          });
        }
      }

      await batch.commit();

      if (mounted) {
        setState(() => _selectedIndex = 0);

        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      }
    }, 'Vehicle removed successfully.');
  }

  Widget _header(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                color: foreground,
              ),
            ),
            const Spacer(),
            Icon(Icons.bolt, color: accent),
            Text(
              'ChargeSpot',
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Change appearance',
              onPressed: () {
                ChargeSpotApp.of(context).toggleTheme();
              },
              icon: Icon(
                isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'THE ELECTRIC EXPERIENCE',
          style: TextStyle(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Your garage.',
          style: TextStyle(
            color: foreground,
            fontSize: 36,
            letterSpacing: -1.8,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          'Your next journey.',
          style: TextStyle(
            color: secondary,
            fontSize: 24,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _panelDecoration(),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR COLLECTION',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${count.toString().padLeft(2, '0')} '
                      '${count == 1 ? 'Vehicle' : 'Vehicles'}',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor:
                      accent.withValues(alpha: 0.12),
                  foregroundColor: accent,
                ),
                tooltip: 'Add vehicle',
                onPressed: _busy
                    ? null
                    : () => _vehicleForm(),
                icon: const Icon(Icons.add, size: 28),
              ),
            ],
          ),
        ),
      ],
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: accent.withValues(alpha: 0.15),
      ),
    );
  }

  Widget _vehicleCard(
    Map<String, dynamic> data,
    int index,
    int total,
  ) {
    final primary = data['isPrimary'] == true;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF142B52),
                  const Color(0xFF080F1C),
                ]
              : [
                  const Color(0xFFE4EEFF),
                  const Color(0xFFB9CFEF),
                ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _GarageGridPainter(accent),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '${(index + 1).toString().padLeft(2, '0')}'
                  ' — SIGNATURE COLLECTION',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    letterSpacing: 1.7,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '${data['brand'] ?? ''}'.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 14,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${data['model'] ?? ''}'.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                Text(
                  '${data['year'] ?? ''} / Electric',
                  style: TextStyle(color: secondary),
                ),
                Expanded(
  child: Stack(
    alignment: Alignment.center,
    children: [
      Positioned(
        bottom: 25,
        child: Container(
          width: 280,
          height: 35,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 45,
                spreadRadius: 12,
              ),
            ],
          ),
        ),
      ),
      Positioned.fill(
        child: Center(
          child: Image.asset(
            'assets/images/electric_car.png',
            width: 650,
            fit: BoxFit.contain,
          ),
        ),
      ),
    ],
  ),
),
                Row(
                  children: [
                    Icon(
                      primary
                          ? Icons.check_circle
                          : Icons.electric_car,
                      color: accent,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        primary
                            ? 'Primary vehicle'
                            : 'Electric vehicle',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${index + 1} / $total',
                      style: TextStyle(color: secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(
                  color: accent.withValues(alpha: 0.18),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _spec(
                      '${data['batteryCapacity'] ?? '-'} kWh',
                      'CAPACITY',
                    ),
                    _spec(
                      '${data['connector'] ?? '-'}',
                      'CONNECTOR',
                    ),
                    _spec(
                      '${data['year'] ?? '-'}',
                      'MODEL YEAR',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _spec(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foreground,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: secondary,
              fontSize: 9,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 28,
        bottom: 16,
      ),
      child: Text(
        title,
        style: TextStyle(
          color: foreground,
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _overviewCard(
    IconData icon,
    String value,
    String label,
    bool battery,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 25),
          const SizedBox(height: 16),
          SizedBox(
            height: 85,
            width: double.infinity,
            child: CustomPaint(
              painter: _SpecificationPainter(
                accent,
                battery,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              color: foreground,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: secondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _managementTile(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback? onTap,
  ) {
    return Material(
  color: Colors.transparent,
  child: ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      leading: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: secondary,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: secondary,
      ),
         onTap: onTap,
  ),
);
  }

  Widget _addButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor:
              isDark ? background : Colors.white,
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: _busy
            ? null
            : () => _vehicleForm(),
        child: const Row(
          children: [
            Icon(Icons.add_circle_outline, size: 29),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expand your garage',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Add a new electric vehicle',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward),
          ],
        ),
      ),
    );
  }

  Widget _emptyGarage() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          SizedBox(
  height: 240,
  width: double.infinity,
  child: Image.asset(
    'assets/images/electric_car.png',
    fit: BoxFit.contain,
  ),
),
          const SizedBox(height: 20),
          Text(
            'Your garage awaits.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foreground,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add your first electric vehicle to personalize '
            'your charging experience.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),
          _addButton(),
        ],
      ),
    );
  }

  Widget _buildGarage(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final index = docs.isEmpty
        ? 0
        : _selectedIndex.clamp(0, docs.length - 1).toInt();

    final selected = docs.isEmpty ? null : docs[index];

    final data = selected?.data() ?? {};

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            22, 16, 22, 30,
          ),
          children: [
            _header(docs.length),
            const SizedBox(height: 25),

            if (_busy)
              LinearProgressIndicator(color: accent),

            if (docs.isEmpty)
              _emptyGarage()
            else ...[
              SizedBox(
height: 470,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: docs.length,
                  onPageChanged: (value) {
                    setState(() => _selectedIndex = value);
                  },
                  itemBuilder: (context, i) {
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 2,
                      ),
                      child: _vehicleCard(
                        docs[i].data(),
                        i,
                        docs.length,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(docs.length, (i) {
                  return AnimatedContainer(
                    duration:
                        const Duration(milliseconds: 250),
                    margin:
                        const EdgeInsets.symmetric(
                      horizontal: 3,
                    ),
                    width: i == index ? 27 : 6,
                    height: 5,
                    decoration: BoxDecoration(
                      color: i == index
                          ? accent
                          : secondary.withValues(alpha: 0.3),
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  );
                }),
              ),

              _sectionTitle('Vehicle overview'),

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _overviewCard(
                      Icons.battery_charging_full,
                      '${data['batteryCapacity']} kWh',
                      'Battery specification',
                      true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _overviewCard(
                      Icons.electrical_services,
                      '${data['connector']}',
                      'Charging compatibility',
                      false,
                    ),
                  ),
                ],
              ),

              _sectionTitle('Vehicle management'),

              Container(
                decoration: _panelDecoration(),
                child: Column(
                  children: [
                    _managementTile(
                      Icons.tune,
                      'Customize vehicle',
                      'Edit your vehicle information',
                      accent,
                      _busy
                          ? null
                          : () => _vehicleForm(
                                document: selected,
                              ),
                    ),

                    if (data['isPrimary'] != true) ...[
                      const Divider(height: 1),
                      _managementTile(
                        Icons.star_outline,
                        'Set as primary',
                        'Use as your preferred vehicle',
                        accent,
                        _busy
                            ? null
                            : () => _setPrimary(selected!),
                      ),
                    ],

                    const Divider(height: 1),

                    _managementTile(
                      Icons.delete_outline,
                      'Remove vehicle',
                      'Manage your collection',
                      const Color(0xFFEF7185),
                      _busy
                          ? null
                          : () => _removeVehicle(selected!),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
              _addButton(),
            ],

            const SizedBox(height: 30),

            Center(
              child: Text(
                'DESIGNED FOR THE FUTURE',
                style: TextStyle(
                  color: secondary,
                  fontSize: 9,
                  letterSpacing: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please sign in to continue.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          stream: vehicles
              .orderBy('createdAt')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: accent,
                      size: 40,
                    ),
                    const SizedBox(height: 16),
                    const Text('Unable to load your garage.'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(
                  color: accent,
                ),
              );
            }

            return _buildGarage(snapshot.data!.docs);
          },
        ),
      ),
    );
  }
}

class _GarageGridPainter extends CustomPainter {
  final Color color;

  _GarageGridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.045)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 26) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y < size.height; y += 26) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    final rings = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.5),
        45 + i * 26.0,
        rings,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _GarageGridPainter oldDelegate,
  ) => oldDelegate.color != color;
}



class _SpecificationPainter extends CustomPainter {
  final Color color;
  final bool battery;

  _SpecificationPainter(this.color, this.battery);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / 150)
        .clamp(0.0, size.height / 90)
        .toDouble();

    canvas.save();

    canvas.translate(
      (size.width - 150 * scale) / 2,
      (size.height - 90 * scale) / 2,
    );

    canvas.scale(scale);

    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    if (battery) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 22, 125, 50),
          const Radius.circular(9),
        ),
        outline,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(137, 36, 6, 22),
          const Radius.circular(3),
        ),
        Paint()..color = color,
      );

      for (int i = 0; i < 7; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              15 + i * 16.0,
              29,
              12,
              36,
            ),
            const Radius.circular(3),
          ),
          Paint()
            ..color = color.withValues(alpha: 0.35),
        );
      }
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(34, 7, 82, 76),
          const Radius.circular(24),
        ),
        outline,
      );

      for (final point in [
        const Offset(75, 22),
        const Offset(54, 33),
        const Offset(96, 33),
        const Offset(63, 47),
        const Offset(87, 47),
        const Offset(60, 67),
        const Offset(90, 67),
      ]) {
        canvas.drawCircle(point, 5, outline);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _SpecificationPainter oldDelegate,
  ) =>
      oldDelegate.color != color ||
      oldDelegate.battery != battery;
}
