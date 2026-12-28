import 'package:flutter/material.dart';

import '../../../viewmodels/verify_email_view_model.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  late final VerifyEmailViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = VerifyEmailViewModel(
      onMessage: (message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      onVerified: () {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      },
    );
    viewModel.addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    viewModel
      ..removeListener(_onViewModelChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: const Text('Verify your email'),
        backgroundColor: const Color(0xFFF8F9FD),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFFEFEDFF),
                  child: Icon(
                    Icons.mark_email_read_outlined,
                    size: 42,
                    color: purple,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Check your inbox',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'We sent a secure verification link to:',
                  style: TextStyle(color: Colors.blueGrey),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.email,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Open the email and tap the link. Then return here to finish creating your account.',
                  style: TextStyle(color: Colors.blueGrey, height: 1.5),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: viewModel.isLoading
                        ? null
                        : viewModel.checkVerification,
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: viewModel.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text("I've verified my email"),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : viewModel.resendVerificationEmail,
                  child: const Text(
                    'Resend verification email',
                    style: TextStyle(color: purple),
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
