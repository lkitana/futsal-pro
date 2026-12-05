/// Dilempar repository saat input tidak lolos aturan bisnis.
/// Pesannya sudah dalam bahasa Indonesia dan aman ditampilkan ke pengguna.
class ValidationException implements Exception {
  ValidationException(this.errors);

  ValidationException.single(String message) : errors = [message];

  final List<String> errors;

  String get message => errors.join('\n');

  @override
  String toString() => message;
}
