import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/api.dart';

class PostRidePage extends StatefulWidget {
  const PostRidePage({super.key});

  @override
  State<PostRidePage> createState() => _PostRidePageState();
}

class _PostRidePageState extends State<PostRidePage> {
  final _formKey = GlobalKey<FormState>();
  final _pickupC = TextEditingController();
  final _dropC = TextEditingController();
  final _fareC = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _selectedTime = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));
  int _seats = 3;
  bool _loading = false;

  static const _navy = Color(0xFF042D4A);

  @override
  void dispose() {
    _pickupC.dispose();
    _dropC.dispose();
    _fareC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _submitRide() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final departure = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // FIX: fare must be sent as a number (double), not a String
      // Backend validator uses isDecimal() which requires a numeric type
      final fareValue = double.tryParse(_fareC.text.trim()) ?? 0.0;

      await Api.postRide({
        'pickup_location': _pickupC.text.trim(),
        'destination': _dropC.text.trim(),
        'departure_time': departure.toIso8601String(),
        'total_seats': _seats,
        'fare': fareValue,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride posted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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
        title: const Text('Post a Ride',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Route ──
              const Text('Route Details',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 15),
              TextFormField(
                controller: _pickupC,
                decoration: _dec('Where are you leaving from?', Icons.my_location),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter pickup location' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _dropC,
                decoration: _dec('Where are you going?', Icons.location_on),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter destination' : null,
              ),

              // ── Schedule ──
              const SizedBox(height: 30),
              const Text('Schedule',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _scheduleTile(
                      label: 'Date',
                      value: DateFormat('MMM d, yyyy').format(_selectedDate),
                      icon: Icons.calendar_today,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _scheduleTile(
                      label: 'Time',
                      value: _selectedTime.format(context),
                      icon: Icons.access_time,
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),

              // ── Ride Details ──
              const SizedBox(height: 30),
              const Text('Ride Details',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),
              _buildSeatCounter(),
              const SizedBox(height: 15),
              TextFormField(
                controller: _fareC,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _dec('Fare per seat (Rs)', Icons.money),
                validator: (v) {
                  final val = double.tryParse(v?.trim() ?? '');
                  if (val == null || val <= 0) return 'Enter a valid fare amount';
                  return null;
                },
              ),

              // ── Submit ──
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _loading ? null : _submitRide,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Text('Post Ride',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        suffixIcon: Icon(icon, color: _navy),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );

  Widget _scheduleTile({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                    child: Text(value,
                        style: const TextStyle(fontWeight: FontWeight.w500))),
                Icon(icon, size: 18, color: _navy),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Available Seats',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          Row(
            children: [
              IconButton(
                onPressed: () =>
                    setState(() { if (_seats > 1) _seats--; }),
                icon: const Icon(Icons.remove_circle_outline, color: _navy),
              ),
              Text('$_seats',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () =>
                    setState(() { if (_seats < 9) _seats++; }),
                icon: const Icon(Icons.add_circle, color: _navy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
