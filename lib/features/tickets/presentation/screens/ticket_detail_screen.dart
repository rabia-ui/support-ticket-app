import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/badges.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/ticket_model.dart';
import '../providers/ticket_providers.dart';
import '../providers/comment_controller.dart';
import '../../../admin/presentation/providers/admin_ticket_controller.dart';
import '../widgets/comment_bubble.dart';

/// Full ticket view: details, attachment preview, comment thread, and
/// (admin only) a status dropdown + ability to post replies.
class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final success = await ref.read(commentControllerProvider.notifier).post(
          ticketId: widget.ticketId,
          comment: text,
        );

    if (success) {
      _commentController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't post reply. Try again."), backgroundColor: AppColors.danger),
      );
    }
  }

  Future<void> _updateStatus(TicketStatus newStatus) async {
    final success = await ref.read(adminTicketControllerProvider.notifier).updateStatus(
          ticketId: widget.ticketId,
          status: newStatus,
        );

    if (success) {
      ref.invalidate(ticketDetailProvider(widget.ticketId));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't update status."), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailProvider(widget.ticketId));
    final commentsAsync = ref.watch(ticketCommentsStreamProvider(widget.ticketId));
    final isAdmin = ref.watch(isAdminProvider);
    final postingComment = ref.watch(commentControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Ticket Details')),
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => ErrorStateWidget(
          onRetry: () => ref.invalidate(ticketDetailProvider(widget.ticketId)),
        ),
        data: (ticket) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Row(
                      children: [
                        PriorityBadge(priority: ticket.priority),
                        const SizedBox(width: AppSpacing.sm),
                        StatusBadge(status: ticket.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(ticket.title, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Raised ${DateFormat('MMM d, yyyy • h:mm a').format(ticket.createdAt)}'
                      '${ticket.userEmail != null ? ' by ${ticket.userEmail}' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(ticket.description, style: Theme.of(context).textTheme.bodyMedium),
                    if (ticket.attachmentUrl != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text('Attachment', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: CachedNetworkImage(
                          imageUrl: ticket.attachmentUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200,
                          placeholder: (context, url) => Container(
                            height: 200,
                            color: AppColors.background,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 200,
                            color: AppColors.background,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                    ],
                    if (isAdmin) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text('Update Status', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: TicketStatus.values.map((status) {
                          final isSelected = ticket.status == status;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.sm),
                              child: ChoiceChip(
                                label: Center(child: Text(status.label, style: const TextStyle(fontSize: 12))),
                                selected: isSelected,
                                onSelected: (_) => _updateStatus(status),
                                selectedColor: status.color,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                backgroundColor: AppColors.surface,
                                side: BorderSide(color: isSelected ? status.color : AppColors.border),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    Text('Conversation', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    commentsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (err, st) => const Text(
                        "Couldn't load comments.",
                        style: TextStyle(color: AppColors.danger),
                      ),
                      data: (comments) {
                        if (comments.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                            child: Text(
                              'No replies yet. The support team will respond here soon.',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          );
                        }
                        return Column(
                          children: comments.map((c) => CommentBubble(comment: c)).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: const InputDecoration(
                            hintText: 'Write a reply...',
                          ),
                          minLines: 1,
                          maxLines: 3,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        onPressed: postingComment ? null : _postComment,
                        icon: postingComment
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}