import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({super.key});

  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {

  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<String> banners = [
    "https://img.freepik.com/free-photo/pills-spilled-from-bottle-orange-background_23-2148285511.jpg",
    "https://img.freepik.com/free-photo/medicine-tablets-pills-capsules_23-2148533452.jpg",
    "https://img.freepik.com/free-photo/medicine-tablets-pills-capsules_23-2148533456.jpg",
    "https://img.freepik.com/free-photo/medicine-tablets-pills-capsules_23-2148533453.jpg",
    "https://img.freepik.com/free-photo/medicine-tablets-pills-capsules_23-2148533454.jpg"
  ];

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {

        if (_currentIndex < banners.length - 1) {
          _currentIndex++;
        } else {
          _currentIndex = 0;
        }

        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Column(
      children: [

        /// 🔥 Slider
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            itemCount: banners.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    banners[index],
                    fit: BoxFit.cover,
                    width: double.infinity,

                    /// 🔥 SHIMMER WHILE LOADING
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return _buildShimmer();
                    },

                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: theme.colorScheme.surface,
                        child: const Center(
                          child: Icon(Icons.broken_image),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        /// 🔥 Dot Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: _currentIndex == index ? 20 : 8,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? theme.colorScheme.primary
                    : Colors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),

        const SizedBox(height: 5),
      ],
    );
  }
}