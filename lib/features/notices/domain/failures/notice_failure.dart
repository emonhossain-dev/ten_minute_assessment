enum NoticeFailureKind { offline, server, unknown }

/// The only error type the presentation layer ever sees.
class NoticeFailure implements Exception {
  const NoticeFailure(this.kind);

  final NoticeFailureKind kind;

  @override
  String toString() => 'NoticeFailure(${kind.name})';
}
