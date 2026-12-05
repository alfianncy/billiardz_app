import 'package:flutter/foundation.dart';
import 'package:billiardz/features/billiard_booking/application/services/booking_service.dart';
import 'package:billiardz/features/billiard_booking/domain/entities/booking_entity.dart';

class BookingNotifier extends ChangeNotifier {
  final BookingService _service;

  BookingNotifier({BookingService? service})
      : _service = service ?? BookingService();

  List<BookingEntity> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _lastReservasiId;

  List<BookingEntity> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get lastReservasiId => _lastReservasiId;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // READ
  Future<void> loadBookings({int? userId}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final all = await _service.getBookings();
      if (userId == null) {
        _bookings = all;
      } else {
        _bookings = all
            .where((b) =>
                b.toJson()['user_id']?.toString() == userId.toString())
            .toList();
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchBookings({int? userId}) => loadBookings(userId: userId);
  Future<void> getBookings({int? userId}) => loadBookings(userId: userId);
  Future<void> loadUserBookings({int? userId}) =>
      loadBookings(userId: userId);

  // CREATE (pembayaran & halaman sukses ditangani BookingService)
  Future<bool> addBooking({
    int? userId,
    required int mejaId,
    String? namaPemesan,
    required String jamMulai,
    required int durasiJam,
    required int totalHarga,
    String? metodePembayaran,
    String? catatan,
    String? tanggalMain,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _lastReservasiId = null;
    try {
      final hasil = await _service.createBooking(
        userId: userId,
        mejaId: mejaId,
        namaPemesan: namaPemesan,
        jamMulai: jamMulai,
        durasiJam: durasiJam,
        totalHarga: totalHarga,
        metodePembayaran: metodePembayaran,
        catatan: catatan,
        tanggalMain: tanggalMain,
      );
      _lastReservasiId = int.tryParse('${hasil['id']}');
      await loadBookings(userId: userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // UPDATE
  Future<bool> editBooking(BookingEntity booking, {int? userId}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _service.updateBooking(booking);
      await loadBookings(userId: userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // DELETE
  Future<bool> removeBooking(Object id, {int? userId}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _service.deleteBooking(id);
      await loadBookings(userId: userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}