import 'package:flutter/material.dart';
import 'verify_email_screen.dart';

import '../../../viewmodels/signup_view_model.dart';

/// App colors in one place. Login screen mein bhi yehi colors hain, to
/// dono ko `lib/app_colors.dart` mein move karke share kar sakte hain.
class _Palette {
  static const purple = Color(0xFF5140EB);
  static const background = Color(0xFFF8F9FD);
  static const border = Color(0xFFE0E4EF);
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late final SignupViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = SignupViewModel(
      onMessage: (message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(message)),
          );
      },
      onSuccess: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyEmailScreen(
              email: viewModel.emailController.text.trim(),
            ),
          ),
        );
      },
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

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Palette.background,
      appBar: AppBar(
        title: const Text('Join your campus'),
        backgroundColor: _Palette.background,
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          // Fixed width ki jagah maxWidth: chhoti screens par overflow nahi hoga.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AutofillGroup(
              child: Form(
                key: viewModel.formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'A community that looks out for each other.',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 18),
                    ),
                    const SizedBox(height: 30),

                    _textField(
                      controller: viewModel.nameController,
                      label: 'Full name',
                      keyboardType: TextInputType.name,
                      capitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      validator: viewModel.required,
                    ),
                    _textField(
                      controller: viewModel.emailController,
                      label: 'University email',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: viewModel.validateEmail,
                    ),
                    _textField(
                      controller: viewModel.idController,
                      label: 'Student / employee ID',
                      validator: viewModel.required,
                    ),

                    // Department
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: _inputStyle('Department'),
                        items: SignupViewModel.departments
                            .map(
                              (name) => DropdownMenuItem(
                            value: name,
                            child: Text(name),
                          ),
                        )
                            .toList(),
                        onChanged: viewModel.isLoading
                            ? null
                            : (value) {
                          viewModel.setDepartment(value);
                        },
                        validator: (value) =>
                        value == null ? 'Select a department' : null,
                      ),
                    ),

                    _textField(
                      controller: viewModel.phoneController,
                      label: 'Phone number (optional)',
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      validator: viewModel.validatePhone,
                    ),

                    // Password
                    TextFormField(
                      controller: viewModel.passwordController,
                      enabled: !viewModel.isLoading,
                      obscureText: viewModel.hidePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: _inputStyle(
                        'Password',
                        helper: 'At least 8 characters, including a number',
                        suffixIcon: IconButton(
                          tooltip: viewModel.hidePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            viewModel.hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: viewModel.isLoading
                              ? null
                              : () {
                            viewModel.toggleHidePassword();
                          },
                        ),
                      ),
                      validator: viewModel.validatePassword,
                      onFieldSubmitted: (_) {
                        if (!viewModel.isLoading) viewModel.signup();
                      },
                    ),
                    const SizedBox(height: 12),

                    // Terms
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: _Palette.purple,
                      title: const Text(
                        'I accept the Terms and Privacy Policy',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: viewModel.accepted,
                      onChanged: viewModel.isLoading
                          ? null
                          : (value) {
                        viewModel.setAccepted(value ?? false);
                      },
                    ),
                    if (viewModel.showTermsError)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'Please accept the terms to continue',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: viewModel.isLoading ? null : viewModel.signup,
                        style: FilledButton.styleFrom(
                          backgroundColor: _Palette.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                            : const Text('Create account'),
                      ),
                    ),
                    TextButton(
                      onPressed:
                      viewModel.isLoading ? null : () => Navigator.pop(context),
                      child: const Text('Already have an account? Log in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Reusable text field (name, email, ID, phone).
  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !viewModel.isLoading,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        textInputAction: TextInputAction.next,
        autofillHints: autofillHints,
        autocorrect: keyboardType != TextInputType.emailAddress,
        decoration: _inputStyle(label),
        validator: validator,
      ),
    );
  }

  /// Shared styling for all fields.
  InputDecoration _inputStyle(
      String label, {
        String? helper,
        Widget? suffixIcon,
      }) {
    OutlineInputBorder outline(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      helperText: helper,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      border: outline(_Palette.border),
      enabledBorder: outline(_Palette.border),
      focusedBorder: outline(_Palette.purple, 2),
    );
  }
}