class ApiConfig {
  // Change this to your computer's IP when testing on physical device
  // On emulator: use 10.0.2.2
  // On physical device: use your laptop's IP (find with ipconfig/ifconfig)
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String wsUrl = 'http://10.0.2.2:3000/tracking';
  
  // Endpoints
  static const String login = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String pois = '/pois';
  static const String bookings = '/bookings';
  static const String myBookings = '/bookings/my-bookings';
  
  // Driver endpoints
  static const String acceptRide = '/driver/accept-ride';
  static const String driverMyRides = '/driver/my-rides';
  static const String driverRide = '/driver/ride'; // + /:id
  static const String driverRideStatus = '/driver/ride'; // + /:id/status
}