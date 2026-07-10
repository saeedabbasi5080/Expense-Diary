class CacheException implements Exception {
  const CacheException([this.message = 'خطا در دسترسی به داده‌های محلی']);
  final String message;
}
