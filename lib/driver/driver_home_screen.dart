
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'driver_profile_screen.dart';
import 'driver_stations_screen.dart';
import 'driver_bookings_screen.dart';
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() =>
      _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen>
    with SingleTickerProviderStateMixin {

  int _selectedIndex = 0;

  late final AnimationController _animation;

  static const Color neon = Color(0xFF38D9FF);
  static const Color blue = Color(0xFF3675FF);

  final List<String> _titles = [
    'Home',
    'Stations',
    'Bookings',
    'History',
    'Profile',
  ];

  final List<IconData> _icons = [
    Icons.home_outlined,
    Icons.ev_station_outlined,
    Icons.calendar_month_outlined,
    Icons.history,
    Icons.person_outline,
  ];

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

  Color get accent => isDark ? neon : blue;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _changePage(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [blue, neon],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: blue.withValues(alpha: 0.35),
                blurRadius: 22,
              ),
            ],
          ),
          child: const Icon(
            Icons.bolt,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ChargeSpot',
                style: TextStyle(
                  color: foreground,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                'POWER YOUR JOURNEY',
                style: TextStyle(
                  color: secondary,
                  fontSize: 9,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _changePage(4),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accent.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              Icons.person_outline,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return InkWell(
      onTap: () => _changePage(1),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: accent.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Find a charging station',
                style: TextStyle(
                  color: secondary,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.tune,
              color: accent,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF142B52),
            Color(0xFF09162B),
            Color(0xFF07101E),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: neon.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: 0.15),
            blurRadius: 35,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return CustomPaint(
                  painter: _TechPainter(_animation.value),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: neon.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: neon.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    'EV CHARGING NETWORK',
                    style: TextStyle(
                      color: neon,
                      fontSize: 10,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'The future\nis electric.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Find. Connect. Charge.',
                  style: TextStyle(
                    color: Color(0xFF91AACD),
                    fontSize: 14,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _ElectricCarPainter(
                          _animation.value,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: neon,
                      foregroundColor:
                          const Color(0xFF07101E),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => _changePage(1),
                    child: const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bolt),
                        SizedBox(width: 8),
                        Text(
                          'Explore Stations',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward,
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: foreground,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            color: secondary,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _actionCard(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    int index,
  ) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _changePage(index),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: color.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 24,
                    ),
                  ),
                  Icon(
                    Icons.arrow_outward,
                    color: secondary,
                    size: 17,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= 760 ? 4 : 2;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          mainAxisExtent: 155,
          children: [
            _actionCard(
              Icons.ev_station_outlined,
              'Find Stations',
              'Explore chargers',
              accent,
              1,
            ),
            _actionCard(
              Icons.calendar_month_outlined,
              'My Bookings',
              'Manage reservations',
              const Color(0xFF927BFF),
              2,
            ),
            _actionCard(
              Icons.history,
              'Charging History',
              'Previous sessions',
              const Color(0xFF21BFA5),
              3,
            ),
            _actionCard(
              Icons.directions_car_outlined,
              'My Profile',
              'Account & vehicles',
              const Color(0xFFF4A64D),
              4,
            ),
          ],
        );
      },
    );
  }

  Widget _buildHome() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1050,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            22, 20, 22, 30,
          ),
          children: [
            _header(),
            const SizedBox(height: 34),
            Text(
              'WELCOME BACK',
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ready for your\nnext journey?',
              style: TextStyle(
                color: foreground,
                fontSize: 31,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your next charge is just a tap away.',
              style: TextStyle(
                color: secondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            _searchBar(),
            const SizedBox(height: 24),
            _heroCard(),
            const SizedBox(height: 32),
            _sectionTitle(
              'Quick Access',
              'Everything you need, in one place.',
            ),
            const SizedBox(height: 18),
            _quickActions(),
            const SizedBox(height: 26),
            Center(
              child: Text(
                'CHARGESPOT  •  DRIVE THE FUTURE',
                style: TextStyle(
                  color: secondary,
                  fontSize: 9,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                _icons[_selectedIndex],
                color: accent,
                size: 44,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _titles[_selectedIndex],
              style: TextStyle(
                color: foreground,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'This section is under development.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigationBar() {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          14, 0, 14, 12,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: accent.withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 25,
            ),
          ],
        ),
        child: Row(
          children: List.generate(5, (index) {
            final selected = _selectedIndex == index;

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _changePage(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? accent.withValues(alpha: 0.13)
                            : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(14),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: accent.withValues(
                                    alpha: 0.12,
                                  ),
                                  blurRadius: 16,
                                ),
                              ]
                            : [],
                      ),
                      child: Icon(
                        _icons[index],
                        color: selected ? accent : secondary,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _titles[index],
                      style: TextStyle(
                        color: selected ? accent : secondary,
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 250),
                      width: selected ? 17 : 0,
                      height: 3,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
          child: _selectedIndex == 0
    ? _buildHome()
    : _selectedIndex == 1
        ? const DriverStationsScreen()
        : _selectedIndex == 2
            ? const DriverBookingsScreen()
            : _selectedIndex == 4
                ? const DriverProfileScreen()
                : _buildPlaceholder(),
          ),
        ),
      ),
      bottomNavigationBar: _navigationBar(),
    );
  }
}

class _TechPainter extends CustomPainter {
  final double progress;

  _TechPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF38D9FF)
          .withValues(alpha: 0.045)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final center = Offset(
      size.width * 0.82,
      size.height * 0.35,
    );

    final ringPaint = Paint()
      ..color = const Color(0xFF38D9FF)
          .withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(
        center,
        45 + i * 28.0,
        ringPaint,
      );
    }

    final arcPaint = Paint()
      ..color = const Color(0xFF38D9FF)
          .withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 100),
      progress * math.pi * 2,
      math.pi * 0.7,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TechPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _ElectricCarPainter extends CustomPainter {
  final double progress;

  _ElectricCarPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / 340,
      size.height / 180,
    );

    canvas.save();

    canvas.translate(
      (size.width - 340 * scale) / 2,
      (size.height - 180 * scale) / 2,
    );

    canvas.scale(scale);

    const cyan = Color(0xFF38D9FF);

    final pulse =
        0.65 + 0.35 * math.sin(progress * math.pi * 2);

    final platform = Rect.fromCenter(
      center: const Offset(170, 143),
      width: 300,
      height: 52,
    );

    final glow = Paint()
      ..color = cyan.withValues(alpha: 0.13)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, 18);

    canvas.drawOval(platform, glow);

    final ring = Paint()
      ..color = cyan.withValues(alpha: 0.5 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawOval(platform, ring);

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(170, 143),
        width: 260,
        height: 38,
      ),
      ring,
    );

    final body = Path()
      ..moveTo(24, 111)
      ..quadraticBezierTo(27, 91, 56, 83)
      ..lineTo(87, 75)
      ..quadraticBezierTo(110, 43, 147, 40)
      ..lineTo(196, 40)
      ..quadraticBezierTo(231, 42, 254, 73)
      ..lineTo(292, 82)
      ..quadraticBezierTo(316, 89, 318, 108)
      ..lineTo(318, 124)
      ..quadraticBezierTo(315, 133, 300, 134)
      ..lineTo(42, 134)
      ..quadraticBezierTo(24, 131, 24, 111)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE1F3FF),
          Color(0xFF668CB8),
          Color(0xFF233E64),
          Color(0xFF0A172A),
        ],
      ).createShader(
        const Rect.fromLTWH(20, 40, 300, 100),
      );

    canvas.drawPath(body, bodyPaint);

    canvas.drawPath(
      body,
      Paint()
        ..color = cyan.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final windows = Path()
      ..moveTo(99, 75)
      ..quadraticBezierTo(118, 48, 148, 47)
      ..lineTo(193, 47)
      ..quadraticBezierTo(222, 48, 242, 75)
      ..close();

    canvas.drawPath(
      windows,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF142F4E),
            Color(0xFF07101E),
          ],
        ).createShader(
          const Rect.fromLTWH(99, 47, 143, 28),
        ),
    );

    final detail = Paint()
      ..color = const Color(0xFF203D60)
      ..strokeWidth = 2;

    canvas.drawLine(
      const Offset(170, 47),
      const Offset(170, 124),
      detail,
    );

    canvas.drawLine(
      const Offset(245, 78),
      const Offset(235, 124),
      detail,
    );

    canvas.drawLine(
      const Offset(112, 91),
      const Offset(130, 91),
      detail,
    );

    canvas.drawLine(
      const Offset(190, 91),
      const Offset(208, 91),
      detail,
    );

    for (final x in [79.0, 264.0]) {
      final center = Offset(x, 128);

      canvas.drawCircle(
        center,
        23,
        Paint()..color = const Color(0xFF050A12),
      );

      canvas.drawCircle(
        center,
        16,
        Paint()
          ..color = const Color(0xFF6988AC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;

        canvas.drawLine(
          center,
          center + Offset(
            math.cos(angle) * 13,
            math.sin(angle) * 13,
          ),
          Paint()
            ..color = const Color(0xFF8EADCF)
            ..strokeWidth = 2,
        );
      }

      canvas.drawCircle(
        center,
        5,
        Paint()..color = cyan,
      );
    }

    final light = Paint()
      ..color = cyan
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(288, 90),
      const Offset(312, 96),
      Paint()
        ..color = cyan.withValues(alpha: 0.8)
        ..strokeWidth = 10
        ..maskFilter =
            const MaskFilter.blur(BlurStyle.normal, 8),
    );

    canvas.drawLine(
      const Offset(288, 90),
      const Offset(312, 96),
      light,
    );

    canvas.drawLine(
      const Offset(29, 98),
      const Offset(45, 92),
      Paint()
        ..color = const Color(0xFFFF5277)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      const Offset(108, 129),
      const Offset(235, 129),
      Paint()
        ..color = cyan.withValues(alpha: pulse)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _ElectricCarPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress;
  }
}
