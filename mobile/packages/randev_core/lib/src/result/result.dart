/// Functional Result type for error handling without exceptions.
/// 
/// Usage:
/// ```dart
/// Result<Booking> result = await repository.getBooking(id);
/// result.when(
///   success: (booking) => print(booking),
///   failure: (error) => showError(error),
/// );
/// ```
sealed class Result<T> {
  const Result();

  factory Result.success(T data) = Success<T>;
  factory Result.failure(AppError error) = Failure<T>;

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get data => switch (this) {
    Success<T>(data: final d) => d,
    Failure<T>() => null,
  };

  AppError? get error => switch (this) {
    Success<T>() => null,
    Failure<T>(error: final e) => e,
  };

  R when<R>({
    required R Function(T data) success,
    required R Function(AppError error) failure,
  }) =>
      switch (this) {
        Success<T>(data: final d) => success(d),
        Failure<T>(error: final e) => failure(e),
      };

  R maybeWhen<R>({
    R Function(T data)? success,
    R Function(AppError error)? failure,
    required R Function() orElse,
  }) =>
      when(
        success: success ?? orElse,
        failure: failure ?? orElse,
      );

  Result<R> map<R>(R Function(T data) transform) => when(
        success: (data) => Result.success(transform(data)),
        failure: Result.failure,
      );

  Result<R> flatMap<R>(Result<R> Function(T data) transform) => when(
        success: transform,
        failure: Result.failure,
      );

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppError error) onFailure,
  }) =>
      when(success: onSuccess, failure: onFailure);

  T getOrElse(T Function() fallback) => when(
        success: (d) => d,
        failure: (_) => fallback(),
      );

  T getOrNull() => data as T;
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> && runtimeType == other.runtimeType && data == other.data;

  @override
  int get hashCode => data.hashCode;
}

final class Failure<T> extends Result<T> {
  final AppError error;
  const Failure(this.error);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T> && runtimeType == other.runtimeType && error == other.error;

  @override
  int get hashCode => error.hashCode;
}

/// Application error types
sealed class AppError {
  final String message;
  final StackTrace? stackTrace;
  const AppError(this.message, {this.stackTrace});
}

class NetworkError extends AppError {
  final int? statusCode;
  const NetworkError(String message, {this.statusCode, super.stackTrace}) : super(message);
}

class AuthError extends AppError {
  const AuthError(String message, {super.stackTrace}) : super(message);
}

class ValidationError extends AppError {
  final Map<String, List<String>>? errors;
  const ValidationError(String message, {this.errors, super.stackTrace}) : super(message);
}

class ServerError extends AppError {
  final String? code;
  const ServerError(String message, {this.code, super.stackTrace}) : super(message);
}

class CacheError extends AppError {
  const CacheError(String message, {super.stackTrace}) : super(message);
}

class NotFoundError extends AppError {
  const NotFoundError(String message, {super.stackTrace}) : super(message);
}

class UnknownError extends AppError {
  final dynamic error;
  const UnknownError(String message, {this.error, super.stackTrace}) : super(message);
}
