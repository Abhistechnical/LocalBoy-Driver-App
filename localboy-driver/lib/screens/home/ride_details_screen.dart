import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/driver_provider.dart';
import '../../models/booking.dart';
import 'tracking_screen.dart';

class RideDetailsScreen extends StatefulWidget {
  final String bookingId;

  const RideDetailsScreen({super.key, required this.bookingId});

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  Booking? _booking;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRideDetails();
  }

  Future<void> _loadRideDetails() async {
    final provider = context.read<DriverProvider>();
    final booking = await provider.getRideDetails(widget.bookingId);

    if (mounted) {
      setState(() {
        _booking = booking;
        _isLoading = false;
      });
    }
  }

  Future<void> _startRide() async {
    final provider = context.read<DriverProvider>();
    final success =
        await provider.updateRideStatus(widget.bookingId, 'in_progress');

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride started! 🚗'),
          backgroundColor: Colors.green,
        ),
      );
      // Open tracking
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TrackingScreen(
            bookingId: widget.bookingId,
            bookingCode: _booking!.bookingCode,
          ),
        ),
      );
      await _loadRideDetails();
    }
  }

  Future<void> _completeRide() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Ride?'),
        content: const Text('Are you sure you want to mark this ride as completed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
            ),
            child: const Text('Complete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final provider = context.read<DriverProvider>();
    final success =
        await provider.updateRideStatus(widget.bookingId, 'completed');

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride completed! ✅'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ride Details'),
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_booking == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ride Details'),
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load ride details'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _booking!.bookingCode,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status card
          _buildStatusCard(),
          const SizedBox(height: 16),

          // Tourist info
          if (_booking!.user != null) _buildTouristCard(),
          const SizedBox(height: 16),

          // Ride info
          _buildRideInfoCard(),
          const SizedBox(height: 16),

          // Itinerary
          if (_booking!.itinerary != null && _booking!.itinerary!.isNotEmpty)
            _buildItineraryCard(),
          const SizedBox(height: 24),

          // Action buttons
          _buildActionButtons(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (_booking!.status) {
      case 'accepted':
        statusColor = Colors.blue;
        statusLabel = 'Accepted - Ready to Start';
        statusIcon = Icons.check_circle;
        break;
      case 'in_progress':
        statusColor = Colors.green;
        statusLabel = 'Trip in Progress';
        statusIcon = Icons.directions_car;
        break;
      case 'completed':
        statusColor = Colors.grey;
        statusLabel = 'Completed';
        statusIcon = Icons.done_all;
        break;
      default:
        statusColor = Colors.orange;
        statusLabel = _booking!.status;
        statusIcon = Icons.info;
    }

    return Card(
      color: statusColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 32),
            const SizedBox(width: 16),
            Text(
              statusLabel,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTouristCard() {
    final tourist = _booking!.user!;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tourist Info',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.person, size: 20, color: Colors.blue),
                const SizedBox(width: 10),
                Text(
                  tourist['name'] ?? 'Tourist',
                  style: GoogleFonts.poppins(fontSize: 15),
                ),
              ],
            ),
            if (tourist['phone'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone, size: 20, color: Colors.blue),
                  const SizedBox(width: 10),
                  Text(
                    tourist['phone'],
                    style: GoogleFonts.poppins(fontSize: 15),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRideInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ride Details',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _infoRow(Icons.calendar_today, 'Date',
                DateFormat('dd MMM yyyy').format(_booking!.tripDate)),
            _infoRow(Icons.access_time, 'Start Time', _booking!.startTime),
            _infoRow(
                Icons.inventory_2,
                'Package',
                _booking!.packageType == 'half_day'
                    ? 'Half Day (4 hrs)'
                    : 'Full Day (8 hrs)'),
            _infoRow(Icons.location_on, 'Pickup', _booking!.hotelAddress),
            _infoRow(Icons.payments, 'Amount',
                '₹${_booking!.totalAmount.toStringAsFixed(0)}'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1B5E20)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Itinerary',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_booking!.itinerary!.length} stops',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF1B5E20),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            ..._booking!.itinerary!.asMap().entries.map((entry) {
              final index = entry.key;
              final stop = entry.value;
              final poiName = stop.poi?['name'] ?? 'Stop ${index + 1}';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: const Color(0xFF1B5E20),
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        poiName,
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_booking!.status == 'accepted') {
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: _startRide,
          icon: const Icon(Icons.play_arrow, size: 24),
          label: Text(
            'Start Ride',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      );
    }

    if (_booking!.status == 'in_progress') {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrackingScreen(
                      bookingId: widget.bookingId,
                      bookingCode: _booking!.bookingCode,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.map),
              label: Text(
                'Open Map',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _completeRide,
              icon: const Icon(Icons.done_all),
              label: Text(
                'Complete Ride',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
