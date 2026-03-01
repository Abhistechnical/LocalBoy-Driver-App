import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../servies/api_service.dart';

class DriverProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<Booking> _myRides = [];
  Booking? _currentRide;
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<Booking> get myRides => _myRides;
  Booking? get currentRide => _currentRide;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Accept ride by booking code
  Future<Booking?> acceptRide(String bookingCode) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await _api.post('/driver/accept-ride', data: {
        'booking_code': bookingCode.trim().toUpperCase(),
      });

      final booking = Booking.fromJson(response.data);
      _successMessage = 'Ride accepted successfully!';
      _isLoading = false;
      notifyListeners();

      // Refresh rides list
      await fetchMyRides();
      return booking;
    } catch (e) {
      _error = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Fetch driver's accepted rides
  Future<void> fetchMyRides() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/driver/my-rides');
      _myRides = (response.data as List)
          .map((booking) => Booking.fromJson(booking))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = _parseError(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get ride details
  Future<Booking?> getRideDetails(String rideId) async {
    try {
      final response = await _api.get('/driver/ride/$rideId');
      _currentRide = Booking.fromJson(response.data);
      notifyListeners();
      return _currentRide;
    } catch (e) {
      _error = _parseError(e);
      notifyListeners();
      return null;
    }
  }

  // Update ride status
  Future<bool> updateRideStatus(String rideId, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _api.patch('/driver/ride/$rideId/status', data: {
        'status': status,
      });
      _isLoading = false;
      notifyListeners();
      await fetchMyRides();
      return true;
    } catch (e) {
      _error = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('404')) {
      return 'Booking code not found';
    } else if (e.toString().contains('409')) {
      return 'This ride has already been accepted';
    } else if (e.toString().contains('400')) {
      return 'This ride cannot be accepted';
    }
    return 'Something went wrong. Please try again.';
  }
}
