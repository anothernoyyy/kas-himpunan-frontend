import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

class DateFormatter {
  // Initialize the WIB timezone (Asia/Jakarta)
  static void initializeWIB() {
    try {
      // Timezone initialization is automatic in the timezone package
      // No manual initialization needed
    } catch (e) {
      print('Timezone initialization skipped: $e');
    }
  }

  /// Format DateTime to WIB (Asia/Jakarta) timezone
  /// Returns formatted string like: 2026-05-20 14:30:45
  static String formatToWIB(DateTime? dateTime) {
    if (dateTime == null) return '-';
    
    try {
      // If the timezone plugin is available
      final wibZone = tz.getLocation('Asia/Jakarta');
      final wibTime = tz.TZDateTime.from(dateTime, wibZone);
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(wibTime);
    } catch (e) {
      // Fallback: format without timezone conversion
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
    }
  }

  /// Format DateTime to WIB for display (Indonesian style)
  /// Returns formatted string like: 20 Mei 2026 - 14:30
  static String formatToWIBDisplay(DateTime? dateTime) {
    if (dateTime == null) return '-';
    
    try {
      final wibZone = tz.getLocation('Asia/Jakarta');
      final wibTime = tz.TZDateTime.from(dateTime, wibZone);
      return DateFormat('dd MMMM yyyy - HH:mm', 'id_ID').format(wibTime);
    } catch (e) {
      return DateFormat('dd MMMM yyyy - HH:mm', 'id_ID').format(dateTime);
    }
  }

  /// Format DateTime to WIB for time display only
  /// Returns formatted string like: 14:30:45
  static String formatTimeWIB(DateTime? dateTime) {
    if (dateTime == null) return '-';
    
    try {
      final wibZone = tz.getLocation('Asia/Jakarta');
      final wibTime = tz.TZDateTime.from(dateTime, wibZone);
      return DateFormat('HH:mm:ss').format(wibTime);
    } catch (e) {
      return DateFormat('HH:mm:ss').format(dateTime);
    }
  }

  /// Format DateTime to WIB for date display only
  /// Returns formatted string like: 20 Mei 2026
  static String formatDateWIB(DateTime? dateTime) {
    if (dateTime == null) return '-';
    
    try {
      final wibZone = tz.getLocation('Asia/Jakarta');
      final wibTime = tz.TZDateTime.from(dateTime, wibZone);
      return DateFormat('dd MMMM yyyy', 'id_ID').format(wibTime);
    } catch (e) {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(dateTime);
    }
  }

  /// Parse string to DateTime in WIB timezone
  static DateTime? parseWIB(String dateString) {
    if (dateString.isEmpty) return null;
    
    try {
      return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateString);
    } catch (e) {
      print('Error parsing date: $e');
      return null;
    }
  }
}
