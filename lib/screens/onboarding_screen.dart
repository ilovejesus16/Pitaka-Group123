import 'package:flutter/material.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> pages = [
    {
      "image": "assets/onboarding1.png",
      "title": "Take control of your finances",
      "desc": "Track every expense & income effortlessly and save more money"
    },
    {
      "image": "assets/onboarding2.png",
      "title": "Visualize your spending",
      "desc": "Clear charts and reports to understand your finances"
    },
  ];

  void _nextPage() {
    if (_currentIndex < pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: pages.length,
        itemBuilder: (context, index) {
          final page = pages[index];
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(page["image"]!, width: 200, height: 200),
              const SizedBox(height: 20),
              Text(page["title"]!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Text(page["desc"]!, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _nextPage,
                child: Text(index == pages.length - 1 ? "Get Started" : "Next"),
              )
            ],
          );
        },
      ),
    );
  }
}
