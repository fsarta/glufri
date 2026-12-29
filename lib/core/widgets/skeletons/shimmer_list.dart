// lib/core/widgets/skeletons/shimmer_list.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Un widget che mostra una lista di scheletri con un effetto shimmer.
class ShimmerList extends StatelessWidget {
  /// Il widget "scheletro" da mostrare ripetutamente.
  final Widget skeletonCard;

  /// Quanti scheletri mostrare.
  final int length;

  const ShimmerList({super.key, required this.skeletonCard, this.length = 5});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
      highlightColor: isDark ? Colors.grey.shade600 : Colors.grey.shade100,
      child: ListView.builder(
        itemCount: length,
        itemBuilder: (context, index) => skeletonCard,
      ),
    );
  }
}
