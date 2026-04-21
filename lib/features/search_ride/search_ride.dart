import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/api.dart';

class SearchRidePage extends StatefulWidget {
  const SearchRidePage({super.key});
  @override
  State<SearchRidePage> createState() => _SearchRidePageState();
}

class _SearchRidePageState extends State<SearchRidePage> {
  final _pickupC = TextEditingController();
  final _dropC = TextEditingController();
  String _genderPref = 'both';
  List<dynamic> _results = [];
  bool _searching = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _pickupC.dispose();
    _dropC.dispose();
    super.dispose();
  }

  Future<void> _doSearch() async {
    FocusScope.of(context).unfocus();
    setState(() { _searching = true; _hasSearched = true; });
    try {
      final results = await Api.searchRides({
        'pickup': _pickupC.text.trim(),
        'destination': _dropC.text.trim(),
        'gender_pref': _genderPref,
        'seats_needed': '1',
      });
      setState(() => _results = results);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Search failed. Please try again.')));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text('Find a Ride', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _pickupC,
                      decoration: const InputDecoration(
                        labelText: 'Pickup Point',
                        prefixIcon: Icon(Icons.my_location, color: Color(0xFF0A2540)),
                        border: InputBorder.none,
                      ),
                    ),
                    const Divider(height: 1),
                    TextField(
                      controller: _dropC,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                        prefixIcon: Icon(Icons.location_on, color: Colors.red),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _genderPref,
                      decoration: const InputDecoration(
                        labelText: 'Gender Filter',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'both', child: Text('No Gender Preference')),
                        DropdownMenuItem(value: 'male', child: Text('Male Drivers Only')),
                        DropdownMenuItem(value: 'female', child: Text('Female Drivers Only')),
                      ],
                      onChanged: (v) => setState(() => _genderPref = v!),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A2540),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _searching ? null : _doSearch,
                        child: _searching
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Search Rides', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _searching
                ? const Center(child: CircularProgressIndicator())
                : !_hasSearched
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('Enter your route and tap Search', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : _results.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey),
                                SizedBox(height: 12),
                                Text('No rides found matching your criteria', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _results.length,
                            itemBuilder: (c, i) => _RideResultTile(
                              ride: _results[i],
                              onBooked: _doSearch,
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _RideResultTile extends StatefulWidget {
  final Map ride;
  final VoidCallback? onBooked;
  const _RideResultTile({required this.ride, this.onBooked});

  @override
  State<_RideResultTile> createState() => _RideResultTileState();
}

class _RideResultTileState extends State<_RideResultTile> {


  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final fare = ride['fare'];
    final fareStr = fare != null ? 'Rs ${double.tryParse(fare.toString())?.toStringAsFixed(0) ?? fare}' : '-';

    String? departureStr;
    try {
      final dt = DateTime.parse(ride['departure_time']?.toString() ?? '');
      departureStr = DateFormat('MMM d, h:mm a').format(dt.toLocal());
    } catch (_) {
      departureStr = ride['departure_time']?.toString();
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF0A2540).withOpacity(0.1),
                  child: const Icon(Icons.person, color: Color(0xFF0A2540)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ride['driver_name'] ?? 'Driver'}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        '${ride['car_make'] ?? ''} ${ride['car_model'] ?? ''}'.trim(),
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(fareStr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0A2540))),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(departureStr ?? '-', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const Spacer(),
                const Icon(Icons.event_seat, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${ride['available_seats'] ?? '-'} seats', style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2540),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/ride-detail',
                      arguments: widget.ride,
                    );
                    if (result == true) widget.onBooked?.call();
                  },
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text('See Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
