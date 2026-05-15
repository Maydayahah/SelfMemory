import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/models/route_plan.dart';

class RoutePlanCard extends StatelessWidget {
  const RoutePlanCard({super.key, required this.plan});
  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MM月dd日 EEEE', 'zh_CN').format(plan.plannedDate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (plan.isCompleted)
                  const Chip(
                    label: Text('已完成'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              dateStr,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            _StopTimeline(stops: plan.stops),
            const SizedBox(height: 12),
            Text(
              plan.aiSuggestion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StopTimeline extends StatelessWidget {
  const _StopTimeline({required this.stops});
  final List<RoutePlanStop> stops;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: stops.map((stop) {
        final isLast = stop == stops.last;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                if (!isLast)
                  Container(width: 2, height: 20, color: Colors.grey[300]),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: Text(
                  stop.locationName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
