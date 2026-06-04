class SessionStore {
  static int? userId;
  static String? userName;
  static String? userEmail;
  static String? userRole;

  static bool get isLoggedIn => userId != null;
  static bool get isAdmin => userRole == 'admin';

  static void setUser(Map<String, dynamic> user) {
    userId = user['id'] as int?;
    userName = user['name'] as String?;
    userEmail = user['email'] as String?;
    userRole = user['role'] as String?;
  }

  static void clear() {
    userId = null;
    userName = null;
    userEmail = null;
    userRole = null;
  }
}