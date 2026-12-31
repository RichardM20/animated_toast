import 'package:flutter/widgets.dart';

/// `Icons.check`, declared here so that the package does not depend on a
/// Material library.
const IconData _checkIcon = IconData(0xe156, fontFamily: 'MaterialIcons');

class DefaultIconWidget extends StatelessWidget {
  const DefaultIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Color(0xFF2196F3),
        shape: BoxShape.circle,
      ),
      child: const Icon(_checkIcon, color: Color(0xFFFFFFFF), size: 16),
    );
  }
}
