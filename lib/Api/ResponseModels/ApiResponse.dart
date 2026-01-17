class ApiResponse<T> {
  final bool status;
  final String message;
  final T? data;

  ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Map<String, dynamic>) fromJsonT,
      ) {
    return ApiResponse<T>(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }
}

class ApiListResponse<T> {
  final bool status;
  final String message;
  final List<T>? data;

  ApiListResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ApiListResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Map<String, dynamic>) fromJsonT,
      ) {
    List<T> parsedList = [];

    if (json['data'] != null && json['data'] is List) {
      parsedList = (json['data'] as List)
          .map((item) => fromJsonT(item as Map<String, dynamic>))
          .toList();
    }

    return ApiListResponse<T>(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: parsedList,
    );
  }
}
