import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/ticket_comment_model.dart';

/// A single chat-style bubble in the ticket comment thread. Admin replies
/// are visually distinct (left-aligned, tinted) from the ticket-raiser's
/// own comments (right-aligned, primary color) so the conversation reads
/// like a support chat at a glance.
class CommentBubble extends StatelessWidget {
  final TicketComment comment;

  const CommentBubble({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    final isAdmin = comment.isFromAdmin;
    final dateFormat = DateFormat('MMM d, h:mm a');

    return Align(
      alignment: isAdmin ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: isAdmin ? AppColors.secondary.withOpacity(0.1) : AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isAdmin ? Icons.support_agent_rounded : Icons.person_rounded,
                  size: 14,
                  color: isAdmin ? AppColors.secondary : AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  isAdmin ? 'Support Team' : 'You',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isAdmin ? AppColors.secondary : AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(comment.comment, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              dateFormat.format(comment.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
