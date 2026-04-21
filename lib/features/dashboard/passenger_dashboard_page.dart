import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../profile/pages/profile_page.dart';
import '../passenger_nav/pass_nav_bar.dart';
import '../../router.dart';

const Color kNavy = Color(0xFF0A2540);

class PassengerDashboardPage extends StatefulWidget {
  const PassengerDashboardPage({super.key});

  @override
  State<PassengerDashboardPage> createState() => _PassengerDashboardPageState();
}

class _PassengerDashboardPageState extends State<PassengerDashboardPage> {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = _hPad(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _tab == 3
            ? const ProfilePage()
            : ListView(
                padding: EdgeInsets.fromLTRB(pad, _gap(context, 14), pad, _gap(context, 24)),
                children: [
                  // Header (no avatar)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Good morning, ${_displayName ?? 'Elara'}!',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _gap(context, 12)),

                  // Search bar
                  TextField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Where are you going?',
                      prefixIcon: const Icon(Icons.search_rounded, color: kNavy),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.search);
                    },
                  ),

                  SizedBox(height: _gap(context, 18)),

                  // Upcoming rides header (no trailing avatars)
                  Row(
                    children: [
                      Text(
                        'Upcoming Rides',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  SizedBox(height: _gap(context, 10)),

                  // Upcoming rides horizontal list
                  SizedBox(
                    height: _gap(context, 170),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _upcoming.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final u = _upcoming[i];
                        return _UpcomingCard(
                          name: u['name']!,
                          car: u['car']!,
                          time: u['time']!,
                          address: u['address']!,
                          onDetails: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Open details for ${u['name']}')),
                            );
                          },
                          scale: _scale(context),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: _gap(context, 20)),

                  // Ride History header
                  Row(
                    children: [
                      Text(
                        'Ride History',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All'),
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
      bottomNavigationBar: PassengerNavBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == 1) {
            Navigator.pushNamed(context, AppRoutes.search);
          } else if (i == 2) {
            Navigator.pushNamed(context, AppRoutes.myBookings);
          } else if (i == 3) {
            Navigator.pushNamed(context, AppRoutes.profile);
          } else {
            setState(() => _tab = i);
          }
        },
      ),
    );
  }

}

// ------- Dummy data -------
final _upcoming = [
  {
    'name': 'Alex Johnson',
    'car': 'Toyota Camry',
    'time': 'Pickup at 10:30 AM',
    'address': '123 Smart St, Anytown',
  },
  {
    'name': 'Priya Patel',
    'car': 'Honda City',
    'time': 'Pickup at 12:15 PM',
    'address': 'City Arena',
  },
];

final _history = [
  {
    'title': 'Downtown Center',
    'subtitle': 'Yesterday',
    'price': 'RS 12.50',
  },
  {
    'title': 'Northside Mall',
    'subtitle': 'Oct 15, 2023',
    'price': 'RS 21.80',
  },
];

// ------- Widgets -------
class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({
    required this.name,
    required this.car,
    required this.time,
    required this.address,
    required this.onDetails,
    required this.scale,
  });

  final String name;
  final String car;
  final String time;
  final String address;
  final VoidCallback onDetails;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final w = (280 * scale).clamp(240, 320).toDouble();

    return Container(
      width: w,
      padding: const EdgeInsets.all(14),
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
          // header row: name only (no avatars)
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(car, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 10),

          Text(time, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(address, style: const TextStyle(color: Colors.black54)),
          const Spacer(),

          SizedBox(
            width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kNavy),
                onPressed: onDetails,
                child: const Text('View Details', style: TextStyle(color: Colors.white)),
              ),
          ),
        ],
      ),
    );
  }
}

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
          // This is an icon box (not an avatar)
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.location_on_outlined, size: 20, color: Colors.black54),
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
