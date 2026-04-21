import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api.dart';

const Color _navy = Color(0xFF0A2540);

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});
  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  List<dynamic> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await Api.getMyBookings();
      setState(() { _bookings = data; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String _formatTime(String? raw) {
    try {
      return DateFormat('MMM d, yyyy  •  h:mm a').format(DateTime.parse(raw ?? '').toLocal());
    } catch (_) { return raw ?? '-'; }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'accepted':  return Colors.green;
      case 'rejected':  return Colors.red;
      case 'cancelled': return Colors.grey;
      case 'completed': return Colors.blue;
      default:          return Colors.orange; // pending
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case 'accepted':  return Icons.check_circle;
      case 'rejected':  return Icons.cancel;
      case 'cancelled': return Icons.block;
      case 'completed': return Icons.task_alt;
      default:          return Icons.hourglass_top;
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'accepted':  return 'Accepted';
      case 'rejected':  return 'Rejected';
      case 'cancelled': return 'Cancelled';
      case 'completed': return 'Completed';
      default:          return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text('My Bookings', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.directions_car_outlined, size: 72, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('No bookings yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Your ride bookings will appear here.',
                        style: TextStyle(color: Colors.grey)),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookings.length,
                    itemBuilder: (_, i) {
                      final b = _bookings[i] as Map;
                      final status = b['booking_status']?.toString();
                      final fare = double.tryParse(b['fare']?.toString() ?? '')?.toStringAsFixed(0) ?? '-';
                      final color = _statusColor(status);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          children: [
                            // Status banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                              child: Row(children: [
                                Icon(_statusIcon(status), size: 16, color: color),
                                const SizedBox(width: 6),
                                Text(_statusLabel(status),
                                    style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                                const Spacer(),
                                Text(_formatTime(b['requested_at']?.toString()),
                                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ]),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Route
                                  Row(children: [
                                    const Icon(Icons.my_location, size: 15, color: Colors.green),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(b['pickup_location']?.toString() ?? '-',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
                                  ]),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    const Icon(Icons.location_on, size: 15, color: Colors.red),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(b['destination']?.toString() ?? '-',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
                                  ]),

                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),

                                  // Driver & car
                                  Row(children: [
                                    const Icon(Icons.person, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(b['driver_name']?.toString() ?? '-',
                                        style: const TextStyle(fontSize: 13)),
                                    const Spacer(),
                                    const Icon(Icons.directions_car, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('${b['car_make'] ?? ''} ${b['car_model'] ?? ''}'.trim(),
                                        style: const TextStyle(fontSize: 13)),
                                  ]),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(_formatTime(b['departure_time']?.toString()),
                                        style: const TextStyle(fontSize: 13, color: Colors.grey)),
                                    const Spacer(),
                                    Text('Rs $fare / seat',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 14, color: _navy)),
                                  ]),

                                  // Show driver phone only if accepted
                                  if (status == 'accepted' && b['driver_phone'] != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.green.shade200),
                                      ),
                                      child: Row(children: [
                                        const Icon(Icons.phone, size: 16, color: Colors.green),
                                        const SizedBox(width: 8),
                                        Text("Driver's contact: ${b['driver_phone']}",
                                            style: const TextStyle(
                                                color: Colors.green, fontWeight: FontWeight.w600)),
                                      ]),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
