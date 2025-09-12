import 'dart:developer' as developer;

class ActivityLogger {
  static const String _tag = 'HealthGPT';

  /// Log user activity to terminal/console
  static void logActivity(String activity, {Map<String, dynamic>? data}) {
    final timestamp = DateTime.now().toIso8601String();
    final message = '[$_tag] $timestamp - $activity';
    
    // Log to console (visible in terminal)
    print('🔥 $message');
    
    // Also log to developer console
    developer.log(
      activity,
      name: _tag,
      time: DateTime.now(),
      level: 800, // INFO level
    );
    
    // If additional data is provided, log that too
    if (data != null && data.isNotEmpty) {
      print('   📊 Data: $data');
      developer.log(
        'Data: $data',
        name: '$_tag-Data',
        time: DateTime.now(),
        level: 800,
      );
    }
  }

  /// Log user login activity
  static void logLogin(String username) {
    logActivity('USER_LOGIN', data: {'username': username});
  }

  /// Log user logout activity
  static void logLogout(String username) {
    logActivity('USER_LOGOUT', data: {'username': username});
  }

  /// Log screen navigation
  static void logScreenNavigation(String from, String to) {
    logActivity('SCREEN_NAVIGATION', data: {'from': from, 'to': to});
  }

  /// Log button press
  static void logButtonPress(String buttonName, String screen) {
    logActivity('BUTTON_PRESS', data: {'button': buttonName, 'screen': screen});
  }

  /// Log API calls
  static void logApiCall(String endpoint, String method) {
    logActivity('API_CALL', data: {'endpoint': endpoint, 'method': method});
  }

  /// Log user input/form submission
  static void logFormSubmission(String formName) {
    logActivity('FORM_SUBMISSION', data: {'form': formName});
  }

  /// Log general user interaction
  static void logUserInteraction(String action, String element) {
    logActivity('USER_INTERACTION', data: {'action': action, 'element': element});
  }

  /// Log app lifecycle events
  static void logAppEvent(String event) {
    logActivity('APP_EVENT', data: {'event': event});
  }
}
