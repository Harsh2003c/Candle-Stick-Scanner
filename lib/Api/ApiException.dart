class ApiStringException implements Exception {
  final String message;

  ApiStringException(this.message);

  @override
  String toString() => message;
}