import 'package:assignmentlifecycle/core/country_provider.dart';
import 'package:assignmentlifecycle/models/assignment_request.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SummaryDialog extends StatelessWidget {
  final AssignmentRequest request;
  final VoidCallback onConfirm;

  const SummaryDialog({
    super.key,
    required this.request,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final countryProvider = Provider.of<CountryProvider>(context, listen: false);
    final country = countryProvider.getCountryByCode(request.destinationCountry);

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'Assignment Summary',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSummaryItem('Employee Name', request.employeeName),
            _buildSummaryItem('Destination Country', country?.name ?? request.destinationCountry),
            _buildSummaryItem('Start Date', _formatDate(request.startDate)),
            if (request.visaType != null && request.visaType!.isNotEmpty)
              _buildSummaryItem('Visa Type', request.visaType!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Edit'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: const Text('Submit Assignment'),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}











