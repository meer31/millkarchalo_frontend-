import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../router.dart';
import '../driver_nav/drv_nav_bar.dart';

const Color kNavy = Color(0xFF0A2540);

class DriverDashboardPage extends StatefulWidget {
  const DriverDashboardPage({super.key});

  @override
  State<DriverDashboardPage> createState() => _DriverDashboardPageState();
}

class _DriverDashboardPageState extends State<DriverDashboardPage> {
  int _tab = 0;
  String? _displayName;
  @override
  void initState() {
    super.initState();
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _displayName = prefs.getString('user_name');
      });
    } catch (e) {
      debugPrint('⚠️ Failed to load name: $e');
    }
  }

  // --------- Responsive helpers ----------
  double _scale(BuildContext c) => (MediaQuery.sizeOf(c).width / 375).clamp(0.85, 1.15);
  double _gap(BuildContext c, double base) => base * _scale(c);
  double _hPad(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return math.max(16, math.min(24, w * 0.06));
  }

  // Height needed for each ride card list row (computed from card internals)
  double _rideListHeight(BuildContext c) {
    final s = _scale(c);
    final mapH = (92 * s).clamp(76, 104).toDouble(); // map box height inside card
    // padding (top+bottom 12+12) + gaps + two text lines + button (44)
    // add a small safety buffer so we never clip on larger text
    return mapH + 140; // empirically safe on small devices and larger text
  }

  @override
  Widget build(BuildContext context) {
    final pad = _hPad(context);

    // Clamp text scale to keep layout stable on large accessibility fonts
    final media = MediaQuery.of(context);
    final clamped = media.copyWith(
      textScaler: media.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.2),
    );

    return MediaQuery(
      data: clamped,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, _gap(context, 14), pad, _gap(context, 24)),
            children: [
              // Header
              Text(
                'Good morning,\n${_displayName ?? 'David'}!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),

              SizedBox(height: _gap(context, 16)),

              // Earnings card
              _EarningsCard(scale: _scale(context)),

              SizedBox(height: _gap(context, 18)),

              // Upcoming Rides
              Text(
                'Upcoming Rides',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: _gap(context, 10)),

              // Use dynamic height so cards never overflow vertically
              SizedBox(
                height: _rideListHeight(context),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _upcoming.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final u = _upcoming[i];
                    return _RideCard(
                      mapLabel: u['map']!,
                      title: u['title']!,
                      pickup: u['pickup']!,
                      onNavigate: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Navigate to ${u['pickup']}')),
                        );
                      },
                      scale: _scale(context),
                    );
                  },
                ),
              ),

              SizedBox(height: _gap(context, 20)),

              // History + See All
              Row(
                children: [
                  Text(
                    'Ride History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      // TODO: Navigator.pushNamed(context, AppRoutes.rideHistory);
                    },
                    child: const Text('See All'),
                  ),
                ],
              ),
              SizedBox(height: _gap(context, 8)),

              // History list
              ..._history.map((h) => _HistoryTile(
                title: h['title']!,
                subtitle: h['subtitle']!,
                price: h['price']!,
              )),
            ],
          ),
        ),

        // Bottom navigation
        bottomNavigationBar: DriverNavBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) {
            if (i == 1) {
              Navigator.pushNamed(context, AppRoutes.postRide);
            } else if (i == 2) {
              Navigator.pushNamed(context, AppRoutes.bookingRequests);
            } else if (i == 3) {
              Navigator.pushNamed(context, AppRoutes.profile);
            } else {
              setState(() => _tab = i);
            }
          },
        ),
      ),
    );
  }
}

// ------- Earnings Card -------
class _EarningsCard extends StatelessWidget {
  const _EarningsCard({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = (14 * scale).clamp(12, 18).toDouble();

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Earning Dashboard',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              )),
          const SizedBox(height: 10),

          // Numbers + mini chart (no overflow)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Left numbers
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's Earnings",
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
                    const SizedBox(height: 6),
                    Text('\$112.50',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        )),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('Weekly total: \$345.60',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
                        const SizedBox(width: 6),
                        Text('↑ 12%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.green.shade600,
                              fontWeight: FontWeight.w700,
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

        ],
      ),
    );
  }
}

// ------- Upcoming Ride Card -------
class _RideCard extends StatelessWidget {
  const _RideCard({
    required this.mapLabel,
    required this.title,
    required this.pickup,
    required this.onNavigate,
    required this.scale,
  });

  final String mapLabel;
  final String title;
  final String pickup;
  final VoidCallback onNavigate;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final w = (280 * scale).clamp(240, 320).toDouble();

    return Container(
      width: w,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Map placeholder (slightly shorter to save space)
          Container(
            height: (92 * scale).clamp(76, 104).toDouble(),
            decoration: BoxDecoration(
              color: const Color(0xFFE8ECF7),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(mapLabel, style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            pickup,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44, // fixed height avoids vertical squeeze
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kNavy),
              onPressed: onNavigate,
              child: const Text('Navigate', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

// ------- History List Item -------
class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final String title;
  final String subtitle;
  final String price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Icon box
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_taxi_outlined, size: 20, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(price, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ------- Dummy Data -------
final _upcoming = [
  {'map': 'Map', 'title': 'Jane D. • 8:30 AM', 'pickup': 'Pickup: 123 Main St'},
  {'map': 'Map', 'title': 'Mike R. • 11:15 AM', 'pickup': 'Pickup: 98 Sunset Ave'},
];

final _history = [
  {'title': 'Trip to Downtown', 'subtitle': 'Yesterday, 4:15 PM', 'price': 'Rs 22.40'},
  {'title': 'Trip to Airport', 'subtitle': 'Oct 24, 9:30 AM', 'price': 'Rs 45.80'},
  {'title': 'Trip to North Suburbs', 'subtitle': 'Oct 23, 6:00 PM', 'price': 'Rs 31.15'},
];
