
import 'package:material_ui/material_ui.dart';
import '../main.dart';
import 'driver_booking_screen.dart';
class StationDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> station;

  const StationDetailsScreen({
    super.key,
    required this.station,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF070D19)
        : const Color(0xFFF0F5FC);

    final surface = isDark
        ? const Color(0xFF101C30)
        : Colors.white;

    final foreground = isDark
        ? const Color(0xFFF1F6FF)
        : const Color(0xFF10203A);

    final secondary = isDark
        ? const Color(0xFF8C9EBB)
        : const Color(0xFF60718B);

    final accent = isDark
        ? const Color(0xFF38D9FF)
        : const Color(0xFF3675FF);

    final green = isDark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);

    final amber = isDark
        ? const Color(0xFFFACC15)
        : const Color(0xFF926400);

    final border = accent.withValues(alpha: 0.18);

    final total = (station['chargers'] as num).toInt();
    final available = (station['available'] as num).toInt();
    final price =
        (station['price'] as num).toStringAsFixed(2);

    Widget metric(
      IconData icon,
      String value,
      String label,
    ) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Icon(icon, color: accent, size: 28),
              const SizedBox(height: 14),
              Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: foreground,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget status(String label, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          '● $label',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    Widget chargerCard(int index) {
      final isAvailable = index < available;

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.electrical_services_rounded,
                color: accent,
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Charger ${index + 1}',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${station['connector']} · ${station['power']} kW',
                    style: TextStyle(
                      color: secondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            status(
              isAvailable ? 'Available' : 'Unavailable',
              isAvailable ? green : amber,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: 950),
            child: ListView(
              padding:
                  const EdgeInsets.fromLTRB(20, 14, 20, 30),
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
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        ChargeSpotApp.of(context)
                            .toggleTheme();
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
                const SizedBox(height: 20),

                // Station hero image
                Container(
                  height: 260,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(26),
                    border: Border.all(color: border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/charging_station.png',
                        fit: BoxFit.cover,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xD9070D19),
                            ],
                            stops: [0.45, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        bottom: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'THE ELECTRIC NETWORK',
                              style: TextStyle(
                                color: Color(0xFF38D9FF),
                                fontSize: 10,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              station['name'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Station information
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius:
                        BorderRadius.circular(24),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Station overview',
                        style: TextStyle(
                          color: foreground,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: accent,
                            size: 19,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              station['location']
                                  .toString(),
                              style: TextStyle(
                                color: secondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${station['distance']} km',
                            style: TextStyle(
                              color: secondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      status(
                        available > 0
                            ? 'Available'
                            : 'Unavailable',
                        available > 0 ? green : amber,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          metric(
                            Icons.bolt_rounded,
                            '${station['power']} kW',
                            'Max power',
                          ),
                          const SizedBox(width: 10),
                          metric(
                            Icons.ev_station_outlined,
                            '$total',
                            'Chargers',
                          ),
                          const SizedBox(width: 10),
                          metric(
                            Icons.payments_outlined,
                            price,
                            'SAR/kWh',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Availability overview
                Text(
                  'Charging availability',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius:
                        BorderRadius.circular(22),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '$available of $total available',
                            style: TextStyle(
                              color: foreground,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${total == 0 ? 0 : (available / total * 100).round()}%',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: total == 0
                              ? 0
                              : available / total,
                          minHeight: 9,
                          color: accent,
                          backgroundColor:
                              accent.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chargers ($total)',
                        style: TextStyle(
                          color: foreground,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      'Demo status',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                ...List.generate(total, chargerCard),

                const SizedBox(height: 20),

                // Booking button
                SizedBox(
                  height: 62,
                  child: ElevatedButton.icon(
                   onPressed: available > 0
    ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DriverBookingScreen(
              station: station,
            ),
          ),
        );
      }
    : null,
                    icon: const Icon(
                      Icons.calendar_month_rounded,
                    ),
                    label: const Text(
                      'Book a Charging Slot',
                      style: TextStyle(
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
                      elevation: 0,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Center(
                  child: Text(
                    'Demo station · Simulated charging data',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 11,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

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
      ),
    );
  }
}
