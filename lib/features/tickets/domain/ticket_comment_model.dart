/// Represents a row in the "ticket_comments" table.
class TicketComment {
  final String id;
  final String ticketId;
  final String userId;
  final String comment;
  final DateTime createdAt;
  final String? authorEmail;
  final String? authorRole;

  const TicketComment({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.comment,
    required this.createdAt,
    this.authorEmail,
    this.authorRole,
  });

  bool get isFromAdmin => authorRole == 'admin';

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    final profileJoin = json['profiles'] as Map<String, dynamic>?;

    return TicketComment(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      userId: json['user_id'] as String,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      authorEmail: profileJoin?['email'] as String?,
      authorRole: profileJoin?['role'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'ticket_id': ticketId,
      'user_id': userId,
      'comment': comment,
    };
  }
}
