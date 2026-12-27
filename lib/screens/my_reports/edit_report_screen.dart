import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../services/reports_repository.dart';
import '../../viewmodels/edit_report_view_model.dart';
import '../../widgets/app_menu_button.dart';

/// Edit form for an existing lost or found report.
///
/// The form is pre-filled with the record's current values and saves the
/// changes back through [ReportsRepository.updateReport].
class EditReportScreen extends StatefulWidget {
  const EditReportScreen({super.key, required this.report, this.repository});

  final ReportItem report;
  final ReportsRepository? repository;

  @override
  State<EditReportScreen> createState() => _EditReportScreenState();
}

class _EditReportScreenState extends State<EditReportScreen> {
  late final EditReportViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = EditReportViewModel(
      report: widget.report,
      repository: widget.repository,
    );
    viewModel.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> _save() async {
    if (!viewModel.formKey.currentState!.validate()) {
      return;
    }

    final saved = await viewModel.save();
    if (saved) {
      Navigator.pop(context, true);
    } else {
      _showMessage('Could not update the report. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF182237)),
          onPressed: viewModel.isSaving ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit report',
          style: TextStyle(
            color: Color(0xFF182237),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: const [AppMenuButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: viewModel.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEDFF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        viewModel.report.isLost
                            ? Icons.search
                            : Icons.volunteer_activism_outlined,
                        color: purple,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          viewModel.report.isLost
                              ? 'Editing a lost item report'
                              : 'Editing a found item report',
                          style: const TextStyle(
                            color: Color(0xFF182237),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                _buildLabel('Item name'),
                TextFormField(
                  key: const ValueKey('edit_item_name'),
                  controller: viewModel.itemNameController,
                  enabled: !viewModel.isSaving,
                  decoration: _inputStyle(),
                  validator: viewModel.requiredValidator,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Category'),
                          DropdownButtonFormField<String>(
                            initialValue: viewModel.category,
                            decoration: _inputStyle(),
                            items: viewModel.categoryOptions
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category),
                                  ),
                                )
                                .toList(),
                            onChanged: viewModel.isSaving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      viewModel.setCategory(value);
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Color'),
                          DropdownButtonFormField<String>(
                            initialValue: viewModel.color,
                            decoration: _inputStyle(),
                            items: viewModel.colorOptions
                                .map(
                                  (color) => DropdownMenuItem(
                                    value: color,
                                    child: Text(color),
                                  ),
                                )
                                .toList(),
                            onChanged: viewModel.isSaving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      viewModel.setColor(value);
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Brand'),
                TextFormField(
                  controller: viewModel.brandController,
                  enabled: !viewModel.isSaving,
                  decoration: _inputStyle(),
                ),
                const SizedBox(height: 16),

                _buildLabel(
                  viewModel.report.isLost ? 'Unique identifiers' : 'Description',
                ),
                TextFormField(
                  key: const ValueKey('edit_description'),
                  controller: viewModel.descriptionController,
                  enabled: !viewModel.isSaving,
                  maxLines: 3,
                  decoration: _inputStyle(),
                ),
                const SizedBox(height: 16),

                _buildLabel(
                  viewModel.report.isLost
                      ? 'Last-seen location'
                      : 'Location found',
                ),
                TextFormField(
                  key: const ValueKey('edit_location'),
                  controller: viewModel.locationController,
                  enabled: !viewModel.isSaving,
                  decoration: _inputStyle().copyWith(
                    suffixIcon: const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Colors.blueGrey,
                    ),
                  ),
                  validator: viewModel.requiredValidator,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(
                            viewModel.report.isLost
                                ? 'Last-seen date'
                                : 'Date found',
                          ),
                          TextFormField(
                            controller: viewModel.dateController,
                            enabled: !viewModel.isSaving,
                            decoration: _inputStyle().copyWith(
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(
                            viewModel.report.isLost
                                ? 'Last-seen time'
                                : 'Time found',
                          ),
                          TextFormField(
                            controller: viewModel.timeController,
                            enabled: !viewModel.isSaving,
                            decoration: _inputStyle().copyWith(
                              suffixIcon: const Icon(
                                Icons.access_time,
                                size: 18,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Status'),
                DropdownButtonFormField<String>(
                  initialValue: viewModel.status,
                  decoration: _inputStyle(),
                  items: viewModel.statusOptions
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(viewModel.statusLabel(status)),
                        ),
                      )
                      .toList(),
                  onChanged: viewModel.isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            viewModel.setStatus(value);
                          }
                        },
                ),
                const SizedBox(height: 16),

                if (viewModel.report.isLost) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Offer a reward',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF182237),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Optional — shown on the report',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: viewModel.offerReward,
                        activeThumbColor: purple,
                        onChanged: viewModel.isSaving
                            ? null
                            : (value) => viewModel.setOfferReward(value),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildLabel('Secret detail (only you can see this)'),
                  TextFormField(
                    controller: viewModel.secretDetailController,
                    enabled: !viewModel.isSaving,
                    decoration: _inputStyle().copyWith(
                      suffixIcon: const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    key: const ValueKey('save_report_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: viewModel.isSaving ? null : _save,
                    child: viewModel.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save changes',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: Color(0xFF182237),
        ),
      ),
    );
  }

  static InputDecoration _inputStyle() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF5140EB), width: 2),
      ),
    );
  }
}
