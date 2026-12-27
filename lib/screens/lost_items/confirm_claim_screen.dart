import 'package:flutter/material.dart';

import '../../viewmodels/confirm_claim_view_model.dart';
import '../../widgets/app_menu_button.dart';

class ConfirmClaimScreen extends StatefulWidget {
  const ConfirmClaimScreen({super.key});

  @override
  State<ConfirmClaimScreen> createState() => _ConfirmClaimScreenState();
}

class _ConfirmClaimScreenState extends State<ConfirmClaimScreen> {
  late final ConfirmClaimViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ConfirmClaimViewModel();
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Confirm it’s yours',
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
                        child: Image.asset(
                          'assets/images/backpack.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ConfirmClaimViewModel.itemTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF182237),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ConfirmClaimViewModel.itemSubtitle,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.blueGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFEDFF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Matched',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: purple,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8F0),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    ConfirmClaimViewModel.matchLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF059669),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ConfirmClaimViewModel.instructions,
                  style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
                const SizedBox(height: 16),
                const Text(
                  'What is inside the front pocket?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF182237),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: viewModel.frontPocketController,
                  decoration: ConfirmClaimViewModel.inputStyle(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Describe a distinctive mark or feature',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF182237),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: viewModel.distinctiveMarkController,
                  decoration: ConfirmClaimViewModel.inputStyle(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Where did you last leave it?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF182237),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: viewModel.lastLocationController,
                  decoration: ConfirmClaimViewModel.inputStyle(),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE0E4EF),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.upload_file_outlined,
                        color: purple,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add proof photo or receipt',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF182237),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Optional · JPG, PNG or PDF · up to 10 MB',
                            style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEDFF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.verified_user_outlined,
                        color: purple,
                        size: 22,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'What happens next?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF182237),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              ConfirmClaimViewModel.whatHappensNext,
                              style:
                                  TextStyle(fontSize: 11, color: Colors.blueGrey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                    onPressed: () {
                      Navigator.pushNamed(context, '/item-returned');
                    },
                    icon: const Icon(Icons.verified_outlined, size: 18),
                    label: const Text(
                      'Submit Claim',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
}
