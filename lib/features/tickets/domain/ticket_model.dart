import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Priority level of a ticket. Using an enum instead of raw strings means
/// the compiler catches typos and we get exhaustive switch-statement checks.
enum TicketPriority {
  low,
  medium,
  high;

  String get dbValue => name; // 'low' | 'medium' | 'high'

  static TicketPriority fromDb(String value) {
    return TicketPriority.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => TicketPriority.medium,
    );
  }

  String get label => switch (this) {
        TicketPriority.low => 'Low',
        TicketPriority.medium => 'Medium',
        TicketPriority.high => 'High',
      };

  Color get color => switch (this) {
        TicketPriority.low => AppColors.priorityLow,
        TicketPriority.medium => AppColors.priorityMedium,
        TicketPriority.high => AppColors.priorityHigh,
      };

  IconData get icon => switch (this) {
        TicketPriority.low => Icons.arrow_downward_rounded,
        TicketPriority.medium => Icons.remove_rounded,
        TicketPriority.high => Icons.arrow_upward_rounded,
      };
}

/// Lifecycle status of a ticket.
enum TicketStatus {
  pending,
  inProgress,
  resolved;

  String get dbValue => switch (this) {
        TicketStatus.pending => 'pending',
        TicketStatus.inProgress => 'in_progress',
        TicketStatus.resolved => 'resolved',
      };

  static TicketStatus fromDb(String value) {
    return TicketStatus.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => TicketStatus.pending,
    );
  }

  String get label => switch (this) {
        TicketStatus.pending => 'Pending',
        TicketStatus.inProgress => 'In Progress',
        TicketStatus.resolved => 'Resolved',
      };

  Color get color => switch (this) {
        TicketStatus.pending => AppColors.statusPending,
        TicketStatus.inProgress => AppColors.statusInProgress,
        TicketStatus.resolved => AppColors.statusResolved,
      };
}

/// Represents a row in the "tickets" table.
class Ticket {
  final String id;
  final String userId;
  final String title;
  final String description;
  final TicketPriority priority;
  final TicketStatus status;
  final String? attachmentUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  // Populated via a Supabase join when we need to show "raised by" (admin view)
  final String? userEmail;

  const Ticket({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.attachmentUrl,
    required this.createdAt,
    required this.updatedAt,
    this.userEmail,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    // When we join profiles, Supabase nests it under the relation name.
    final profileJoin = json['profiles'] as Map<String, dynamic>?;

    return Ticket(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: TicketPriority.fromDb(json['priority'] as String),
      status: TicketStatus.fromDb(json['status'] as String),
      attachmentUrl: json['attachment_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userEmail: profileJoin?['email'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'title': title,
      'description': description,
      'priority': priority.dbValue,
      'status': status.dbValue,
      'attachment_url': attachmentUrl,
    };
  }

  Ticket copyWith({TicketStatus? status, String? attachmentUrl}) {
    return Ticket(
      id: id,
      userId: userId,
      title: title,
      description: description,
      priority: priority,
      status: status ?? this.status,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
      userEmail: userEmail,
    );
  }
}
