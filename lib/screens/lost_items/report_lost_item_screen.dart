import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../viewmodels/report_lost_item_view_model.dart';
import '../../widgets/app_menu_button.dart';

class ReportLostItemScreen extends StatefulWidget {
  const ReportLostItemScreen({super.key});

  @override
  State<ReportLostItemScreen> createState() => _ReportLostItemScreenState();
}

class _ReportLostItemScreenState extends State<ReportLostItemScreen> {
  late final ReportLostItemViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ReportLostItemViewModel(
      onSuccess: () {
        if (mounted) Navigator.pushNamed(context, '/report-scanning');
      },
      onMessage: (message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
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
              onPressed: viewModel.isSubmitting
                  ? null
                  : () => Navigator.pop(context),
            ),
            title: const Text(
              'Report a lost item',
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
                    GestureDetector(
                      onTap: viewModel.pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE0E4EF)),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: viewModel.selectedPhoto != null
                                  ? (kIsWeb
                                      ? Image.network(
                                          viewModel.selectedPhoto!.path,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(viewModel.selectedPhoto!.path),
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        ))
                                  : Image.asset(
                                      'assets/images/backpack.png',
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                        Icons.image,
                                        size: 36,
                                        color: purple,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Add a photo (optional)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF182237),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    viewModel.selectedPhoto != null
                                        ? viewModel.selectedPhoto!.name
                                        : 'Upload from camera or gallery',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: purple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: purple,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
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
                      enabled: !viewModel.isSubmitting,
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
                                items: ReportLostItemViewModel.categoryOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ),
                                    )
                                    .toList(),
                                onChanged: viewModel.isSubmitting
                                    ? null
                                    : viewModel.setCategory,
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
                                items: ReportLostItemViewModel.colorOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ),
                                    )
                                    .toList(),
                                onChanged: viewModel.isSubmitting
                                    ? null
                                    : viewModel.setColor,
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
                      enabled: !viewModel.isSubmitting,
                      decoration: _inputStyle(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Unique identifiers',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.identifiersController,
                      enabled: !viewModel.isSubmitting,
                      decoration: _inputStyle(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Last-seen location',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF182237),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: viewModel.locationController,
                      enabled: !viewModel.isSubmitting,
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
                              const Text(
                                'Last-seen date',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: viewModel.dateController,
                                enabled: !viewModel.isSubmitting,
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
                                'Last-seen time',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF182237),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: viewModel.timeController,
                                enabled: !viewModel.isSubmitting,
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
                              'Optional · a simple thank-you is enough',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.blueGrey),
                            ),
                          ],
                        ),
                        Switch(
                          value: viewModel.offerReward,
                          activeThumbColor: purple,
                          onChanged: viewModel.isSubmitting
                              ? null
                              : viewModel.setOfferReward,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Lost report · visible to campus',
                        style: TextStyle(
                          color: Color(0xFFE65100),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
                        onPressed: viewModel.isSubmitting
                            ? null
                            : () {
                                FocusScope.of(context).unfocus();
                                viewModel.submitLostReport();
                              },
                        child: viewModel.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Submit lost report',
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
      },
    );
  }
}
