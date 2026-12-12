import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../main.dart';
import 'station_details_screen.dart';

class DriverStationsScreen extends StatefulWidget {
  const DriverStationsScreen({super.key});

  @override
  State<DriverStationsScreen> createState() =>
      _DriverStationsScreenState();
}

class _DriverStationsScreenState
    extends State<DriverStationsScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _query = '';
  String _filter = 'Nearest';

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

  Color get border => accent.withValues(alpha: 0.18);

  final _stationStream = FirebaseFirestore.instance
      .collection('stations').snapshots();

  List<Map<String, dynamic>> filteredStations(
      List<Map<String, dynamic>> stations) {
    final result = stations.where((station) {
      final name =
          station['name'].toString().toLowerCase();
      final location =
          station['location'].toString().toLowerCase();

      final matchesSearch =
          name.contains(_query.toLowerCase()) ||
          location.contains(_query.toLowerCase());

      if (!matchesSearch) return false;

      if (_filter == 'Available') {
        return station['available'] > 0;
      }

      if (_filter == 'Fast Charging') {
        return station['power'] >= 50;
      }

      if (_filter == 'CCS2' || _filter == 'Type 2') {
        return station['connector'] == _filter;
      }

      return true;
    }).toList();

    if (_filter == 'Price') {
      result.sort(
        (a, b) => (a['price'] as num)
            .compareTo(b['price'] as num),
      );
    } else {
      result.sort(
        (a, b) => (a['distance'] as num)
            .compareTo(b['distance'] as num),
      );
    }

    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _header() {
    return Row(
      children: [
        Icon(Icons.bolt_rounded,
            color: accent, size: 32),
        Text(
          'ChargeSpot',
          style: TextStyle(
            color: foreground,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        IconButton(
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
    );
  }

  Widget _hero() {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/charging_station.png',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xF5070D19),
                  Color(0xCC070D19),
                  Color(0x00070D19),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                const Text(
                  'EXPLORE THE NETWORK',
                  style: TextStyle(
                    color: Color(0xFF38D9FF),
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Charging',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const Text(
                  'Stations',
                  style: TextStyle(
                    color: Color(0xFF38D9FF),
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Find, check availability,\nand book your charging spot.',
                  style: TextStyle(
                    color: Color(0xFFCAD7E8),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _query = value);
        },
        style: TextStyle(color: foreground),
        decoration: InputDecoration(
          hintText: 'Search station or location...',
          hintStyle: TextStyle(
            color: secondary,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: accent,
          ),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  icon: Icon(
                    Icons.close,
                    color: secondary,
                  ),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _filterChip(String label, IconData icon) {
    final selected = _filter == label;

    return Padding(
      padding: const EdgeInsets.only(right: 9),
      child: Material(
        color: selected ? accent : surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() => _filter = label);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected
                      ? (isDark
                          ? background
                          : Colors.white)
                      : secondary,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? (isDark
                            ? background
                            : Colors.white)
                        : foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip(
              'Nearest', Icons.near_me_outlined),
          _filterChip(
              'Available', Icons.check_circle_outline),
          _filterChip(
              'Fast Charging', Icons.bolt_rounded),
          _filterChip(
              'Price', Icons.payments_outlined),
          _filterChip(
              'CCS2', Icons.electrical_services),
          _filterChip(
              'Type 2', Icons.electrical_services),
        ],
      ),
    );
  }

  Widget _mapPreview() {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StationMapPainter(
              dark: isDark,
              accent: accent,
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'NETWORK OVERVIEW',
                style: TextStyle(
                  color: foreground,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 14,
            child: Text(
              'Illustrative map',
              style: TextStyle(
                color: secondary,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: accent),
        const SizedBox(width: 5),
        Text(
          value,
          style: TextStyle(
            color: secondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _stationCard(Map<String, dynamic> station) {
    final available = station['available'] > 0;

    final statusColor = available
        ? (isDark
            ? const Color(0xFF4ADE80)
            : const Color(0xFF15803D))
        : secondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
         onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => StationDetailsScreen(
        station: station,
      ),
    ),
  );
},
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/charging_station.png',
                        width: 96,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            station['name'],
                            style: TextStyle(
                              color: foreground,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            station['location'],
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 7,
                            crossAxisAlignment:
                                WrapCrossAlignment.center,
                            children: [
                              _metric(
                                Icons.location_on_outlined,
                                '${station['distance']} km',
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  available
                                      ? '● Available'
                                      : '● Unavailable',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: border, height: 1),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  children: [
                    _metric(
                      Icons.bolt_rounded,
                      '${station['power']} kW',
                    ),
                    _metric(
                      Icons.ev_station_outlined,
                      '${station['chargers']} Chargers',
                    ),
                    _metric(
                      Icons.payments_outlined,
                      '${(station['price'] as num).toStringAsFixed(2)} SAR/kWh',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stationStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Unable to load stations.',
              style: TextStyle(color: foreground)));
        }
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: accent));
        }
        final records = snapshot.data!.docs.map((doc) {
          return <String, dynamic>{...doc.data(), 'id': doc.id};
        }).toList();
        final valid = records.where((station) =>
          station['name'] is String && station['location'] is String &&
          station['connector'] is String && station['distance'] is num &&
          station['price'] is num && station['power'] is num &&
          station['chargers'] is int && station['available'] is int &&
          station['available'] >= 0 && station['available'] <= station['chargers']
        ).toList();
        final stations = filteredStations(valid);
        return _buildStations(stations, records.length - valid.length);
      },
    );
  }

  Widget _buildStations(List<Map<String, dynamic>> stations, int invalidCount) {

    return ColoredBox(
      color: background,
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: 1050),
          child: ListView(
            padding:
                const EdgeInsets.fromLTRB(20, 18, 20, 30),
            children: [
              _header(),
              const SizedBox(height: 22),
              _hero(),
              const SizedBox(height: 20),
              _searchBar(),
              const SizedBox(height: 15),
              _filters(),
              const SizedBox(height: 20),
              _mapPreview(),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Nearby Stations',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${stations.length} stations',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Demo stations · Simulated distances',
                style: TextStyle(
                  color: secondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 16),
              if (stations.isEmpty)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 35),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        color: secondary,
                        size: 45,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No stations found',
                        style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              if (invalidCount > 0)
                Text('$invalidCount station records have invalid data.',
                    style: TextStyle(color: secondary)),
              ...stations.map(_stationCard),
              const SizedBox(height: 18),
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
      ),
    );
  }
}

class _StationMapPainter extends CustomPainter {
  final bool dark;
  final Color accent;

  _StationMapPainter({
    required this.dark,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bg = Paint()
      ..color = dark
          ? const Color(0xFF0B192C)
          : const Color(0xFFE2EBF7);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      bg,
    );

    final road = Paint()
      ..color = dark
          ? const Color(0xFF1B3453)
          : const Color(0xFFC0D0E5)
      ..strokeWidth = 5;

    for (double x = -h; x < w + h; x += 48) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + h, h),
        road,
      );
    }

    for (double x = 0; x < w + h; x += 75) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - h, h),
        road,
      );
    }

    final center = Offset(w * 0.50, h * 0.55);

    for (double radius = 25; radius <= 75; radius += 25) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = accent.withValues(alpha: 0.06),
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = accent.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    canvas.drawCircle(
      center,
      10,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      center,
      7,
      Paint()..color = accent,
    );

    final points = [
      Offset(w * 0.22, h * 0.43),
      Offset(w * 0.75, h * 0.32),
      Offset(w * 0.82, h * 0.74),
    ];

    for (final point in points) {
      final pin = Path()
        ..moveTo(point.dx - 10, point.dy + 5)
        ..lineTo(point.dx, point.dy + 20)
        ..lineTo(point.dx + 10, point.dy + 5)
        ..close();

      canvas.drawPath(
        pin,
        Paint()..color = accent,
      );

      canvas.drawCircle(
        point,
        16,
        Paint()..color = accent,
      );

      canvas.drawCircle(
        point,
        12,
        Paint()..color = const Color(0xFF10203A),
      );

      final bolt = Path()
        ..moveTo(point.dx + 2, point.dy - 9)
        ..lineTo(point.dx - 6, point.dy + 1)
        ..lineTo(point.dx - 1, point.dy + 1)
        ..lineTo(point.dx - 3, point.dy + 9)
        ..lineTo(point.dx + 7, point.dy - 3)
        ..lineTo(point.dx + 1, point.dy - 3)
        ..close();

      canvas.drawPath(
        bolt,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _StationMapPainter oldDelegate,
  ) {
    return oldDelegate.dark != dark ||
        oldDelegate.accent != accent;
  }
}
