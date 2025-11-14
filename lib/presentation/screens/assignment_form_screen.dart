import 'package:assignmentlifecycle/core/assigment_provider.dart';
import 'package:assignmentlifecycle/core/country_provider.dart';
import 'package:assignmentlifecycle/models/validators.dart';
import 'package:assignmentlifecycle/presentation/widget/custom_dropdown.dart';
import 'package:assignmentlifecycle/presentation/widget/custom_text_field.dart';
import 'package:assignmentlifecycle/presentation/widget/loading_overlay.dart';
import 'package:assignmentlifecycle/presentation/widget/summary_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AssignmentFormScreen extends StatefulWidget {
  const AssignmentFormScreen({super.key});

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _visaTypeController = TextEditingController();
  

  @override
  void initState() {
    super.initState();
    _loadCountries();
    _initializeForm();
  }

  void _loadCountries() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final countryProvider = context.read<CountryProvider>();
      if (countryProvider.countries.isEmpty) {
        countryProvider.loadCountries();
      }
    });
  }

  void _initializeForm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final assignmentProvider = context.read<AssignmentProvider>();
      _startDateController.text = DateFormat('dd/MM/yyyy')
          .format(assignmentProvider.assignmentRequest.startDate);
    });
  }

  Future<void> _selectDate() async {
    final assignmentProvider = context.read<AssignmentProvider>();
    final currentDate = assignmentProvider.assignmentRequest.startDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 2),
    );

    if (picked != null) {
      assignmentProvider.updateStartDate(picked);
      _startDateController.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  void _showSummary() {
    if (_formKey.currentState!.validate()) {
      final assignmentProvider = context.read<AssignmentProvider>();
      final request = assignmentProvider.assignmentRequest;

      showDialog(
        context: context,
        builder: (context) => SummaryDialog(
          request: request,
          onConfirm: _submitAssignment,
        ),
      );
    }
  }

  void _submitAssignment() {
    final assignmentProvider = context.read<AssignmentProvider>();
    assignmentProvider.submitAssignment();
  }

  void _showSuccessDialog(String message, String assignmentId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Success!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 8),
            Text(
              'Assignment ID: $assignmentId',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AssignmentProvider>().resetForm();
              _visaTypeController.clear();
              _nameController.clear();
            },
            child: const Text('Create New Assignment'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = context.watch<AssignmentProvider>();
    final countryProvider = context.watch<CountryProvider>();

    // Show success dialog when submission is successful
    if (assignmentProvider.submitSuccess != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessDialog(
          assignmentProvider.submitSuccess!,
          'ASG-${DateTime.now().millisecondsSinceEpoch}',
        );
      });
    }

    return LoadingOverlay(
      isLoading: countryProvider.isLoading || assignmentProvider.isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Assignment Request'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          elevation: 0,
          actions: [
            if (assignmentProvider.submitError != null)
              IconButton(
                icon: const Icon(Icons.error),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(assignmentProvider.submitError!),
                      backgroundColor: Theme.of(context).colorScheme.error,
                      action: SnackBarAction(
                        label: 'Dismiss',
                        textColor: Colors.white,
                        onPressed: () => assignmentProvider.clearErrors(),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.assignment,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height:4 ),
                        Text(
                          'Create Assignment Request',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Fill in the details below to create a new assignment request',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Employee Name Field
                CustomTextField(
                  label: 'Employee Name *',
                  controller: _nameController,

                  onChanged: (value) =>
                      assignmentProvider.updateEmployeeName(value),
                  validator: Validators.validateName,
                  hintText: 'Enter employee full name',
                ),

  
const SizedBox(height: 10),

// Destination Country Dropdown
Consumer<CountryProvider>(
  builder: (context, countryProvider, child) {
    final currentRequest = assignmentProvider.assignmentRequest;
    final String? safeValue = currentRequest.destinationCountry.isEmpty ? 
        null : 
        (countryProvider.countries.any((c) => c.code == currentRequest.destinationCountry) ? 
            currentRequest.destinationCountry : null);

    return CustomDropdown<String>(
      label: 'Destination Country *',
      value: safeValue,
      items: countryProvider.countries.map((country) {
        return DropdownMenuItem<String>(
          value: country.code,
          child: Text(country.name),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          assignmentProvider.updateDestinationCountry(value);
        }
      },
      validator: (value) => Validators.validateRequired(value, 'Destination country'),
      hintText: countryProvider.isLoading ? 'Loading countries...' : 'Select destination country',
    );
  },
),

const SizedBox(height: 10),

                // Start Date Field
                CustomTextField(
                  label: 'Start Date *',
                  controller: _startDateController,
                  validator: (_) => Validators.validateDate(
                      assignmentProvider.assignmentRequest.startDate),
                  readOnly: true,
                  onTap: _selectDate,
                  hintText: 'Select start date',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDate,
                  ),
                ),

                const SizedBox(height: 10),

                // Conditional Visa Type Field
                if (assignmentProvider.isInternational) ...[
                  CustomTextField(
                    label: 'Visa Type *',
                    controller: _visaTypeController,
                    onChanged: (value) =>
                        assignmentProvider.updateVisaType(value),
                    validator: (value) => Validators.validateVisaType(
                        value, assignmentProvider.isInternational),
                    hintText: 'e.g., Work Visa, Business Visa',
                  ),
                  const SizedBox(height: 20),
                ],

                const Spacer(),

                // Error Message
                if (assignmentProvider.submitError != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            assignmentProvider.submitError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => assignmentProvider.clearErrors(),
                          iconSize: 16,
                        ),
                      ],
                    ),
                  ),

                if (assignmentProvider.submitError != null)
                  const SizedBox(height: 16),

                // Submit Button
                FilledButton(
                  onPressed: assignmentProvider.isSubmitting ? null : _showSummary,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: assignmentProvider.isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Submitting...'),
                          ],
                        )
                      : const Text(
                          'Review & Submit',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _visaTypeController.dispose();
    super.dispose();
  }
}

