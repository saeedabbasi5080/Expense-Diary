abstract final class Validators {
  static String? validateAmount(String? value) {
    final digits = value?.replaceAll(RegExp(r'[^\d]'), '') ?? '';
    final n = int.tryParse(digits);
    if (n == null || n <= 0) return 'مبلغ را وارد کنید';
    return null;
  }

  static String? validateCategoryName(String? value) {
    if (value == null || value.trim().isEmpty) return 'نام دسته را وارد کنید';
    return null;
  }
}
