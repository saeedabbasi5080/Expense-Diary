abstract class Failure {
  const Failure(this.message);
  final String message;
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'خطا در دسترسی به داده‌های محلی']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
