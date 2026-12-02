import 'package:flutter/material.dart';
import '../../models/material_issue_model.dart';

class MRHeaderInfoCard extends StatelessWidget {
  final MaterialIssueModel header;
  final String actionType;

  const MRHeaderInfoCard({super.key, required this.header, required this.actionType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: (actionType == 'Consume' || actionType == 'Return')
            ? [
          _buildMetric("TOTAL ISSUED QTY", header.totalIssuedQty, theme.primaryColor),
          _buildDivider(),
          _buildMetric("TOTAL RETURNED QTY", header.totalReturnedQty, Colors.orange.shade700),
          _buildDivider(),
          _buildMetric("TOTAL CONSUMED QTY", header.totalConsumedQty, Colors.green.shade700),
        ]
            : [
          _buildMetric("TOTAL REQUESTED QTY", header.totalRequestedQty, Colors.blue.shade700),
          _buildDivider(),
          _buildMetric("TOTAL APPROVED QTY", header.totalApprovedQty, Colors.teal.shade700),
          _buildDivider(),
          _buildMetric("TOTAL ISSUED QTY", header.totalIssuedQty, theme.primaryColor),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 20,
      width: 1,
      color: const Color(0xFFE2E8F0),
    );
  }

  Widget _buildMetric(String label, num? value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.7),
              letterSpacing: 0.5
          ),
        ),
        const SizedBox(height: 3),
        Text(
          "${value ?? 0}",
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1
          ),
        ),
      ],
    );
  }
}
