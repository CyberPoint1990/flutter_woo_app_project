import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;

  const SearchBarWidget({
    super.key,
    this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        height: 55, // Perfect touch target size
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18), // Modern rounded corners
          boxShadow: [
            BoxShadow(
              color: color.primary.withOpacity(0.08), // Halka sa primary color ka glow
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: color.outline.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            // 🔍 SEARCH ICON
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Icon(
                Icons.search_rounded,
                color: color.primary, // Theme ke hisaab se color
                size: 26,
              ),
            ),

            // ✍️ TEXT FIELD
            Expanded(
              child: TextField(
                onChanged: onChanged,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: "Search medicines...",
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),

            // ➖ SEPARATOR LINE
            Container(
              height: 24,
              width: 1.5,
              color: Colors.grey.shade200,
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),

            // 🎛️ FILTER / MIC BUTTON
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(18)),
                onTap: onFilterTap ?? () {},
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 16, 12),
                  child: Icon(
                    Icons.tune_rounded, // Aap isko Icons.mic bhi kar sakte hain
                    color: color.primary,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}