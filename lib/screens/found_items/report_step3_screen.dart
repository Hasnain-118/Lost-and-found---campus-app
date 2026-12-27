import 'package:flutter/material.dart';

import '../../viewmodels/report_step3_view_model.dart';
import '../../widgets/app_menu_button.dart';

class ReportStep3Screen extends StatefulWidget {
  const ReportStep3Screen({super.key});

  @override
  State<ReportStep3Screen> createState() => _ReportStep3ScreenState();
}

class _ReportStep3ScreenState extends State<ReportStep3Screen> {
  late final ReportStep3ViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ReportStep3ViewModel(
      onSuccess: () {
        if (!mounted) return;
        Navigator.pushNamed(context, '/report-success');
      },
      onMessage: (message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
    );
    viewModel.addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    viewModel.removeListener(_onViewModelChanged);
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);

    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> stepData = args is Map<String, dynamic>
        ? args
        : <String, dynamic>{};

    final summaryTitle = viewModel.summaryTitle(stepData);
    final summarySubtitle = viewModel.summarySubtitle(stepData);
    final summaryImageAsset = viewModel.summaryImageAsset(stepData);
    final summaryImageUrl = viewModel.summaryImageUrl(stepData);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF182237)),
          onPressed: viewModel.isSubmitting ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Location & handover',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'STEP 3 OF 3',
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Location',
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
                        color: purple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 20,
                      top: 20,
                      child: Container(
                        width: 80,
                        height: 45,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 30,
                      child: Container(
                        width: 100,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: purple,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              viewModel.selectedLocation,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF182237),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Where did you find it?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF182237),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: viewModel.selectedLocation,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
                  ),
                ),
                items: ReportStep3ViewModel.locations
                    .map(
                      (loc) => DropdownMenuItem(
                        value: loc,
                        child: Text(loc),
                      ),
                    )
                    .toList(),
                onChanged: viewModel.isSubmitting
                    ? null
                    : (v) {
                        if (v != null) viewModel.selectLocation(v);
                      },
              ),
              const SizedBox(height: 10),
              Row(
                children: ReportStep3ViewModel.locationChips.map((chip) {
                  final mapped = viewModel.chipToLocation(chip);
                  final isActive = viewModel.selectedLocation == mapped;
                  return GestureDetector(
                    onTap: viewModel.isSubmitting
                        ? null
                        : () => viewModel.selectLocation(mapped),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF5140EB)
                            : const Color(0xFFEFEDFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        chip,
                        style: TextStyle(
                          color: isActive ? Colors.white : purple,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Who will keep it safe?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF182237),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: viewModel.isSubmitting
                    ? null
                    : () => viewModel.selectHandover(
                        ReportStep3ViewModel.handoverOptions[0],
                      ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: viewModel.selectedHandover ==
                              ReportStep3ViewModel.handoverOptions[0]
                          ? purple
                          : const Color(0xFFE0E4EF),
                      width: viewModel.selectedHandover ==
                              ReportStep3ViewModel.handoverOptions[0]
                          ? 2
                          : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        viewModel.selectedHandover ==
                                ReportStep3ViewModel.handoverOptions[0]
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: viewModel.selectedHandover ==
                                ReportStep3ViewModel.handoverOptions[0]
                            ? purple
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'I\'ll keep it',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF182237),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Meet the verified owner on campus.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.blueGrey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: viewModel.isSubmitting
                    ? null
                    : () => viewModel.selectHandover(
                        ReportStep3ViewModel.handoverOptions[1],
                      ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: viewModel.selectedHandover ==
                              ReportStep3ViewModel.handoverOptions[1]
                          ? purple
                          : const Color(0xFFE0E4EF),
                      width: viewModel.selectedHandover ==
                              ReportStep3ViewModel.handoverOptions[1]
                          ? 2
                          : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        viewModel.selectedHandover ==
                                ReportStep3ViewModel.handoverOptions[1]
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: viewModel.selectedHandover ==
                                ReportStep3ViewModel.handoverOptions[1]
                            ? purple
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Handed to Security Office',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF182237),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Review summary',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF182237),
                ),
              ),
              const SizedBox(height: 10),
              Container(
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
                      child: summaryImageUrl.isNotEmpty
                          ? Image.network(
                              summaryImageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Image.asset(
                                summaryImageAsset,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 40,
                                  color: purple,
                                ),
                              ),
                            )
                          : Image.asset(
                              summaryImageAsset,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.inventory_2_outlined,
                                size: 40,
                                color: purple,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summaryTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF182237),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            summarySubtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8F0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Found',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF059669),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your secret detail stays private. You can update the handover location anytime.',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: viewModel.isSubmitting
                      ? null
                      : () => viewModel.submitFoundItem(stepData),
                  icon: viewModel.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check, size: 18),
                  label: const Text(
                    'Submit found item',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
