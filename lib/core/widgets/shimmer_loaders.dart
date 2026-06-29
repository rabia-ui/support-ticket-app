import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

/// A single skeleton "card" shaped like a ticket list item, used while
/// real data is loading. Repeated a few times via [ShimmerTicketList].
class ShimmerTicketCard extends StatelessWidget {
  const ShimmerTicketCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 60, height: 20, color: Colors.grey.shade300),
                const Spacer(),
                Container(width: 80, height: 20, color: Colors.grey.shade300),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(width: double.infinity, height: 16, color: Colors.grey.shade300),
            const SizedBox(height: AppSpacing.sm),
            Container(width: 200, height: 14, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }
}

/// Shows [count] shimmer cards stacked vertically — drop this in wherever
/// a ticket list is in its loading state.
class ShimmerTicketList extends StatelessWidget {
  final int count;
  const ShimmerTicketList({super.key, this.count = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: count,
      itemBuilder: (context, index) => const ShimmerTicketCard(),
    );
  }
}
