/// Input rules. Each returns null when valid, else the message to show.
abstract final class Validate {
  static const maxDocumentBytes = 5 * 1024 * 1024;
  static const documentTypes = ['jpg', 'jpeg', 'png', 'pdf'];

  static String? document(String name, int size) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    if (!documentTypes.contains(ext)) return 'Use a JPG, PNG or PDF file.';
    if (size == 0) return 'That file is empty. Try another one.';
    if (size > maxDocumentBytes) {
      return 'That file is over 5 MB. Try a smaller one.';
    }
    return null;
  }

  static String? otp(String code) => RegExp(r'^\d{6}$').hasMatch(code.trim())
      ? null
      : 'Enter the 6-digit code.';
}
