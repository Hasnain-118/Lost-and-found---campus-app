import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../services/reports_repository.dart';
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
  static const _baseCategories = <String>[
    'Bags',
    'Electronics',
    'Keys',
    'ID / Cards',
    'Books',
    'Clothing',
    'Accessories',
    'Others',
  ];

  static const _baseColors = <String>[
    'Navy blue',
    'Black',
    'Red',
    'White',
    'Grey',
    'Brown',
    'Green',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();

  late final ReportsRepository _repository;
  late final TextEditingController _itemNameController;
  late final TextEditingController _brandController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _secretDetailController;

  late String _category;
  late String _color;
  late String _status;
  late bool _offerReward;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? FirestoreReportsRepository();

    final report = widget.report;
    _itemNameController = TextEditingController(text: report.itemName);
    _brandController = TextEditingController(text: report.brand);
    _descriptionController = TextEditingController(text: report.description);
    _locationController = TextEditingController(text: report.location);
    _dateController = TextEditingController(text: report.date);
    _timeController = TextEditingController(text: report.time);
    _secretDetailController = TextEditingController(text: report.secretDetail);
    _category = report.category.isEmpty ? 'Bags' : report.category;
    _color = report.color.isEmpty ? 'Navy blue' : report.color;
    _status = _normalisedStatus(report);
    _offerReward = report.offerReward;
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _brandController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _secretDetailController.dispose();
    super.dispose();
  }

  String _normalisedStatus(ReportItem report) {
    final raw = report.status.trim().toLowerCase();
    if (raw.isEmpty) return report.isLost ? 'open' : 'reported';
    if (raw == 'searching') return 'open';
    if (raw == 'handover planned') return 'handover planned';
    return raw;
  }

  List<String> get _categoryOptions {
    final values = List<String>.from(_baseCategories);
    if (!values.contains(_category)) values.add(_category);
    return values;
  }

  List<String> get _colorOptions {
    final values = List<String>.from(_baseColors);
    if (!values.contains(_color)) values.add(_color);
    return values;
  }

  List<String> get _statusOptions {
    final values = widget.report.isLost
        ? <String>['open', 'returned']
        : <String>['reported', 'handover planned', 'returned'];
    if (!values.contains(_status)) values.add(_status);
    return values;
  }

  String _statusLabel(String value) {
    switch (value) {
      case 'open':
        return 'Searching';
      case 'reported':
        return 'Reported';
      case 'handover planned':
        return 'Handover planned';
      case 'returned':
        return 'Returned';
      default:
        if (value.isEmpty) return value;
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final updated = ReportItem(
      id: widget.report.id,
      type: widget.report.type,
      itemName: _itemNameController.text.trim(),
      category: _category,
      color: _color,
      brand: _brandController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      status: _status,
      offerReward: _offerReward,
      secretDetail: _secretDetailController.text.trim(),
      handoverOption: widget.report.handoverOption,
      createdAt: widget.report.createdAt,
      imageAsset: ReportItem.imageForCategory(_category),
    );

    try {
      await _repository.updateReport(updated);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not update the report. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
          onPressed: _isSaving ? null : () => Navigator.pop(context),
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
            key: _formKey,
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
                        widget.report.isLost
                            ? Icons.search
                            : Icons.volunteer_activism_outlined,
                        color: purple,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.report.isLost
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
                  controller: _itemNameController,
                  enabled: !_isSaving,
                  decoration: _inputStyle(),
                  validator: _requiredValidator,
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
                            initialValue: _category,
                            decoration: _inputStyle(),
                            items: _categoryOptions
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category),
                                  ),
                                )
                                .toList(),
                            onChanged: _isSaving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _category = value);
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
                            initialValue: _color,
                            decoration: _inputStyle(),
                            items: _colorOptions
                                .map(
                                  (color) => DropdownMenuItem(
                                    value: color,
                                    child: Text(color),
                                  ),
                                )
                                .toList(),
                            onChanged: _isSaving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _color = value);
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
                  controller: _brandController,
                  enabled: !_isSaving,
                  decoration: _inputStyle(),
                ),
                const SizedBox(height: 16),

                _buildLabel(
                  widget.report.isLost ? 'Unique identifiers' : 'Description',
                ),
                TextFormField(
                  key: const ValueKey('edit_description'),
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  decoration: _inputStyle(),
                ),
                const SizedBox(height: 16),

                _buildLabel(
                  widget.report.isLost
                      ? 'Last-seen location'
                      : 'Location found',
                ),
                TextFormField(
                  key: const ValueKey('edit_location'),
                  controller: _locationController,
                  enabled: !_isSaving,
                  decoration: _inputStyle().copyWith(
                    suffixIcon: const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Colors.blueGrey,
                    ),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(
                            widget.report.isLost
                                ? 'Last-seen date'
                                : 'Date found',
                          ),
                          TextFormField(
                            controller: _dateController,
                            enabled: !_isSaving,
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
                            widget.report.isLost
                                ? 'Last-seen time'
                                : 'Time found',
                          ),
                          TextFormField(
                            controller: _timeController,
                            enabled: !_isSaving,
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
                  initialValue: _status,
                  decoration: _inputStyle(),
                  items: _statusOptions
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(_statusLabel(status)),
                        ),
                      )
                      .toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _status = value);
                          }
                        },
                ),
                const SizedBox(height: 16),

                if (widget.report.isLost) ...[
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
                            'Optional · shown on the report',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _offerReward,
                        activeThumbColor: purple,
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() => _offerReward = value),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildLabel('Secret detail (only you can see this)'),
                  TextFormField(
                    controller: _secretDetailController,
                    enabled: !_isSaving,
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
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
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
