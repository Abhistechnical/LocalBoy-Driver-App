import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/api_config.dart';

class TrackingProvider with ChangeNotifier {
  io.Socket? _socket;
  StreamSubscription<Position>? _positionStream;

  double? _driverLat;
  double? _driverLng;
  double? _driverHeading;
  bool _isTracking = false;
  bool _isConnected = false;
  String? _error;

  double? get driverLat => _driverLat;
  double? get driverLng => _driverLng;
  double? get driverHeading => _driverHeading;
  bool get isTracking => _isTracking;
  bool get isConnected => _isConnected;
  String? get error => _error;

  void connectSocket() {
    _socket = io.io(ApiConfig.wsUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket!.onConnect((_) {
      _isConnected = true;
      notifyListeners();
      debugPrint('🔌 Socket connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      notifyListeners();
      debugPrint('🔌 Socket disconnected');
    });

    _socket!.connect();
  }

  Future<void> startDriverTracking(String bookingId) async {
    if (_socket == null || !_isConnected) {
      connectSocket();
      await Future.delayed(const Duration(seconds: 1));
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _error = 'Location permission denied';
        notifyListeners();
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _error = 'Location permissions are permanently denied';
      notifyListeners();
      return;
    }

    _socket!.emit('driver:join', {'bookingId': bookingId});
    _isTracking = true;
    notifyListeners();

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      _driverLat = position.latitude;
      _driverLng = position.longitude;
      _driverHeading = position.heading;

      _socket!.emit('location:update', {
        'bookingId': bookingId,
        'lat': position.latitude,
        'lng': position.longitude,
        'heading': position.heading,
      });

      notifyListeners();
    });
  }

  void stopTracking() {
    _positionStream?.cancel();
    _positionStream = null;
    _isTracking = false;
    _driverLat = null;
    _driverLng = null;
    _driverHeading = null;
    notifyListeners();
  }

  void disconnect() {
    stopTracking();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
