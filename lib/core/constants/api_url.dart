class ApiUrls {
  ApiUrls._();

  static const String baseUrl = 'https://api.mock.local';

  static const String notices = '/notices';
  static const String readAllNotices = '/notices/read-all';

  static String noticeRead(String id) => '/notices/$id/read';
  static String noticeUnread(String id) => '/notices/$id/unread';
}
