import 'package:flutter/material.dart';

import '../models/onboarding_page.dart';

/// ViewModel for the onboarding carousel.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({this.onOpenLogin});

  final VoidCallback? onOpenLogin;

  final pageController = PageController();
  int currentPage = 0;

  static const List<OnboardingPageContent> pages = [
    OnboardingPageContent(
      title: 'Found something?',
      description: 'Take a photo and help someone find their lost item.',
      imageAsset: 'assets/images/found.png',
    ),
    OnboardingPageContent(
      title: 'Lost something?',
      description: 'Search campus reports to find your belongings.',
      imageAsset: 'assets/images/lost.png',
    ),
    OnboardingPageContent(
      title: 'Find possible matches',
      description: 'Compare item details and locations to find a match.',
      imageAsset: 'assets/images/match.png',
    ),
  ];

  bool get isLastPage => currentPage >= pages.length - 1;
  String get pageCounter => '${currentPage + 1} / ${pages.length}';
  String get actionLabel => isLastPage ? 'Get Started' : 'Continue';

  void onPageChanged(int index) {
    currentPage = index;
    notifyListeners();
  }

  void continueOrFinish() {
    if (isLastPage) {
      openLogin();
      return;
    }
    pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void openLogin() => onOpenLogin?.call();

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
