import 'package:flutter/material.dart';

import '../../viewmodels/report_step2_view_model.dart';
import '../../widgets/app_menu_button.dart';

class ReportStep2Screen extends StatefulWidget {
  const ReportStep2Screen({super.key});

  @override
  State<ReportStep2Screen> createState() => _ReportStep2ScreenState();
}

class _ReportStep2ScreenState extends State<ReportStep2Screen> {
  late final ReportStep2ViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ReportStep2ViewModel();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _continueToLocation() {
    FocusScope.of(context).unfocus();
    final existingArgs = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> payload = existingArgs is Map<String, dynamic>
        ? Map<String, dynamic>.from(existingArgs)
        : <String, dynamic>{};

    final updated = viewModel.buildPayload(payload);
    if (updated == null) return;
    Navigator.pushNamed(context, '/report-step3', arguments: updated);
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF182237)),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Tell us about the item',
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
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'STEP 2 OF 3',
                          style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Details',
                          style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: purple,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: purple,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E4EF),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Item name',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.itemNameController,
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
                              const Text(
                                'Category',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: viewModel.selectedCategory,
                                decoration: _inputStyle(),
                                items: ReportStep2ViewModel.categoryOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ),
                                    )
                                    .toList(),
                                onChanged: viewModel.setCategory,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Color',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: viewModel.selectedColor,
                                decoration: _inputStyle(),
                                items: ReportStep2ViewModel.colorOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ),
                                    )
                                    .toList(),
                                onChanged: viewModel.setColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Brand',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.brandController,
                      decoration: _inputStyle(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.descriptionController,
                      maxLines: 3,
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
                              const Text(
                                'Date found',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: viewModel.dateFoundController,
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
                              const Text(
                                'Time found',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: viewModel.timeFoundController,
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
                    const Text(
                      'Add a secret detail to verify the owner',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.secretDetailController,
                      decoration: _inputStyle().copyWith(
                        suffixIcon: const Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Only you can see the secret detail. We’ll ask claimants to describe it before returning the item.',
                      style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _continueToLocation,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_forward, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Continue to location',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
