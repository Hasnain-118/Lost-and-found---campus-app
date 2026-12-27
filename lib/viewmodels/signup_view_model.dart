import 'package:flutter/material.dart';

import '../services/auth_repository.dart';

/// ViewModel for the signup screen.
///
/// Owns the form state (controllers, department, terms acceptance,
/// loading flag) and delegates account creation to [AuthRepository].
/// Navigation and snackbars are delegated to callbacks.
class SignupViewModel extends ChangeNotifier {
  SignupViewModel({
    AuthRepository? authRepository,
    this.onMessage,
    this.onSuccess,
  }) : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;
  final void Function(String message)? onMessage;
  final void Function()? onSuccess;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  String? department;
  bool hidePassword = true;
  bool accepted = false;
  bool showTermsError = false;
  bool isLoading = false;

  static final List<String> departments = [
    'Software Engineering',
    'Computer Science',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Business Administration',
    'Other',
  ];

  static final RegExp emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp phonePattern = RegExp(r'^\+?[0-9\s-]{7,15}$');

  void toggleHidePassword() {
    hidePassword = !hidePassword;
    notifyListeners();
  }

  void setDepartment(String? value) {
    department = value;
    notifyListeners();
  }

  void setAccepted(bool value) {
    accepted = value;
    showTermsError = !value;
    notifyListeners();
  }

  String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Required';
    if (!emailPattern.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (!phonePattern.hasMatch(phone)) return 'Enter a valid phone number';
    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[0-9]').hasMatch(password)) return 'Include a number';
    return null;
  }

  String friendlySignupError(Object e) => _authRepository.friendlyError(e);

  Future<bool> signup() async {
    final formIsValid = formKey.currentState!.validate();
    showTermsError = !accepted;
    notifyListeners();

    if (!formIsValid || !accepted || isLoading) return false;

    isLoading = true;
    notifyListeners();

    try {
      await _authRepository.signUp(
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        campusId: idController.text.trim(),
        phone: phoneController.text.trim(),
        department: department,
        password: passwordController.text,
      );
      onSuccess?.call();
      return true;
    } catch (e) {
      onMessage?.call(friendlySignupError(e));
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    idController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
