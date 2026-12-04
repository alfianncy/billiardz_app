import 'package:flutter/foundation.dart';
import '../../application/services/booking_service.dart';
import '../../domain/entities/booking_entity.dart';

class BookingNotifier extends ChangeNotifier {
  final BookingService _service;

  BookingNotifier({BookingService? service})
      : _service = service ?? BookingService();

  List<BookingEntity> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BookingEntity> get bookings => List.unmodifiable(_bookings);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBookings({int? userId}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final allBookings = await _service.getBookings();
      _bookings = userId == null
          ? allBookings
          : allBookings.where((item) => item.user_id == userId).toList();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addBooking(BookingEntity newBooking) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _service.createBooking(newBooking);
      await loadBookings(userId: newBooking.user_id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> editBooking(BookingEntity updatedBooking) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _service.updateBooking(updatedBooking);
      await loadBookings(userId: updatedBooking.user_id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> removeBooking(int bookingId, {int? userId}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _service.deleteBooking(bookingId);
      await loadBookings(userId: userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}