import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
               // Show search delegate
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // KPIs Row
            Wrap(
              spacing: 16.0,
              runSpacing: 16.0,
              children: [
                _buildMetricCard(context, 'Overdue Renewals', '12', Colors.red),
                _buildMetricCard(context, 'Due in 30 Days', '8', Colors.orange),
                _buildMetricCard(context, 'Active Customers', '1,204', Colors.blue),
              ],
            ),
            const SizedBox(height: 32),
            Text('Needs Attention', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: Text('List of overdue and upcoming renewals will go here'),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color.withOpacity(0.3), width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color.withOpacity(0.8),
            )),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            )),
          ],
        ),
      ),
    );
  }
}
