/// Month names for display. History stores real dates, so these never touch
/// saved data.
class MonthNames {
  MonthNames._();

  static const List<String> _bn = [
    'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
    'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
  ];

  static const List<String> _en = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  /// Possessive form for sentences: "অক্টোবরের চেয়ে", "মে মাসের চেয়ে".
  static const List<String> _bnOf = [
    'জানুয়ারির', 'ফেব্রুয়ারির', 'মার্চের', 'এপ্রিলের', 'মে মাসের', 'জুনের',
    'জুলাইয়ের', 'আগস্টের', 'সেপ্টেম্বরের', 'অক্টোবরের', 'নভেম্বরের', 'ডিসেম্বরের',
  ];

  static String possessiveBn(int month) => _bnOf[(month - 1).clamp(0, 11)];

  static String of(int month, {required bool bangla}) =>
      (bangla ? _bn : _en)[(month - 1).clamp(0, 11)];

  static String short(int month, {required bool bangla}) {
    final name = of(month, bangla: bangla);
    return bangla ? name : name.substring(0, 3);
  }
}
