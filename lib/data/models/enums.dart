enum BookingStatus {
  pending('pending', 'Pending', 'Pending (DP)'),
  confirmed('confirmed', 'Confirmed', 'Confirmed (Lunas)'),
  cancelled('cancelled', 'Batal', 'Dibatalkan'),
  completed('completed', 'Selesai', 'Selesai');

  const BookingStatus(this.value, this.label, this.labelForm);

  /// Nilai yang disimpan di database.
  final String value;

  /// Label singkat untuk badge.
  final String label;

  /// Label untuk pilihan di form.
  final String labelForm;

  /// Booking yang masih memakai slot dan belum berjalan (pending / confirmed).
  bool get menempatiJadwal => this == pending || this == confirmed;

  static BookingStatus parse(String? value) =>
      values.firstWhere((s) => s.value == value, orElse: () => pending);
}
