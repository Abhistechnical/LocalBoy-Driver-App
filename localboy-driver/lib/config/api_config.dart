class ApiConfig {
  // Change this to your computer's IP when testing on physical device
  // On emulator: use 10.0.2.2
  // On physical device: use your laptop's IP (find with ipconfig/ifconfig)
  static const String baseUrl = 'http://localhost:3000/api';
  static const String wsUrl = 'http://localhost:3000/tracking';
  
  // Auth endpoints
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  
  // Driver endpoints
  static const String acceptRide = '/driver/accept-ride';
  static const String driverMyRides = '/driver/my-rides';
  static const String driverRide = '/driver/ride';
  
  // Document endpoints
  static const String uploadDocument = '/documents/upload';
  static const String myDocuments = '/documents/my-documents';
  static const String documentStatus = '/documents/status';
}
