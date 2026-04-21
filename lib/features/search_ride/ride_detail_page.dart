import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api.dart';

const Color _navy = Color(0xFF0A2540);

class RideDetailPage extends StatefulWidget {
  const RideDetailPage({super.key});
  @override
  State<RideDetailPage> createState() => _RideDetailPageState();
}

class _RideDetailPageState extends State<RideDetailPage> {
  bool _booking = false;
  late Map _ride;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ride = (ModalRoute.of(context)?.settings.arguments as Map?) ?? {};
  }

  String get _fareStr {
    final f = _ride['fare'];
    if (f == null) return '-';
    return 'Rs ${double.tryParse(f.toString())?.toStringAsFixed(0) ?? f}';
  }

  String get _departureStr {
    try {
      final dt = DateTime.parse(_ride['departure_time']?.toString() ?? '');
      return DateFormat('EEEE, MMM d yyyy  •  h:mm a').format(dt.toLocal());
    } catch (_) {
      return _ride['departure_time']?.toString() ?? '-';
    }
  }

  Future<void> _book() async {
    setState(() => _booking = true);
    try {
      final rawId = _ride['id'];
      final rideId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
      if (rideId == null) {
        _snack('Invalid ride data.', error: true);
        return;
      }
      await Api.bookRide(rideId);
      if (!mounted) return;
      _snack('Ride booked successfully! 🎉');
      Navigator.pop(context, true); // return true so list can refresh
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Ride Details', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Banner ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.my_location, color: Colors.greenAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _ride['pickup_location']?.toString() ?? '-',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(children: List.generate(3, (_) => const Text('|', style: TextStyle(color: Colors.white38, height: 0.8)))),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _ride['destination']?.toString() ?? '-',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Schedule & Fare ──
                  _card(children: [
                    _infoRow(Icons.access_time, 'Departure', _departureStr),
                    const Divider(height: 20),
                    _infoRow(Icons.event_seat, 'Available Seats', '${_ride['available_seats'] ?? '-'} seats'),
                    const Divider(height: 20),
                    _infoRow(Icons.payments_outlined, 'Fare per Seat', _fareStr,
                        valueStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _navy)),
                  ]),
                  const SizedBox(height: 14),

                  // ── Driver Info ──
                  _card(children: [
                    const Text('DRIVER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: _navy.withOpacity(0.12),
                          child: const Icon(Icons.person, color: _navy, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _ride['driver_name']?.toString() ?? 'Driver',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Row(children: [
                              const Icon(Icons.shield, size: 13, color: Colors.green),
                              const SizedBox(width: 4),
                              const Text('Verified Driver', style: TextStyle(color: Colors.green, fontSize: 12)),
                            ]),
                          ],
                        ),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 14),

                  // ── Vehicle Info ──
                  if ((_ride['car_make'] ?? '').toString().isNotEmpty)
                    _card(children: [
                      const Text('VEHICLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      _infoRow(Icons.directions_car, 'Car',
                          '${_ride['car_make'] ?? ''} ${_ride['car_model'] ?? ''}'.trim()),
                      if ((_ride['car_color'] ?? '').toString().isNotEmpty) ...[
                        const Divider(height: 16),
                        _infoRow(Icons.palette_outlined, 'Color', _ride['car_color']?.toString() ?? '-'),
                      ],
                      if ((_ride['car_plate'] ?? '').toString().isNotEmpty) ...[
                        const Divider(height: 16),
                        _infoRow(Icons.credit_card, 'Plate No.', _ride['car_plate']?.toString() ?? '-'),
                      ],
                    ]),

                  const SizedBox(height: 28),

                  // ── Book Button ──
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 2,
                      ),
                      onPressed: _booking ? null : _book,
                      child: _booking
                          ? const SizedBox(width: 22, height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_outline, color: Colors.white),
                                const SizedBox(width: 10),
                                Text('Book Ride  •  $_fareStr',
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _infoRow(IconData icon, String label, String value, {TextStyle? valueStyle}) => Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value, style: valueStyle ?? const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ]),
          ),
        ],
      );
}
