import 'package:flutter/material.dart';

import '../navigation/main_shell.dart';
import '../viewmodels/custom_bottom_nav_view_model.dart';

/// Shared bottom navigation bar used across the authenticated app.
///
/// Items and selection state come from [CustomBottomNavViewModel]; this widget
/// only renders the bar and forwards tab/report actions.
class CustomBottomNav extends StatefulWidget {
  const CustomBottomNav({super.key, this.currentIndex});

  final int? currentIndex;

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  late final CustomBottomNavViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = CustomBottomNavViewModel(currentIndex: widget.currentIndex);
  }

  @override
  void didUpdateWidget(covariant CustomBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      viewModel.updateCurrentIndex(widget.currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
            child: Row(
              children: [
                for (final item in CustomBottomNavViewModel.items) ...[
                  if (item.isReportAction)
                    _buildReportButton(context, item)
                  else
                    _buildNavItem(context, item),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportButton(BuildContext context, BottomNavItem item) {
    const purple = Color(0xFF5140EB);

    return Expanded(
      child: GestureDetector(
        key: const ValueKey('bottom_nav_Report'),
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pushNamed(context, '/report-selection'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: CustomBottomNavViewModel.iconBandHeight,
              width: double.infinity,
              child: Center(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: purple,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Report',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blueGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, BottomNavItem item) {
    const purple = Color(0xFF5140EB);
    final isSelected = viewModel.isSelected(item);

    return Expanded(
      child: InkWell(
        key: ValueKey('bottom_nav_${item.label}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (!isSelected && item.tabIndex != null) {
            MainShell.goToTab(context, item.tabIndex!);
          }
        },
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: CustomBottomNavViewModel.iconBandHeight,
                width: double.infinity,
                child: Center(
                  child: Icon(
                    item.icon,
                    color: isSelected ? purple : Colors.blueGrey,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected ? purple : Colors.blueGrey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
