import 'package:flutter/material.dart';
import 'package:eneam_projet/config/app_color.dart';
import 'welcome_page.dart';

class ImprovedOnboardingAnimation extends StatefulWidget {
  const ImprovedOnboardingAnimation({super.key});

  @override
  State<ImprovedOnboardingAnimation> createState() =>
      _ImprovedOnboardingAnimationState();
}

class _ImprovedOnboardingAnimationState
    extends State<ImprovedOnboardingAnimation> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _pageOffset = 0.0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: "Trouvez rapidement un prestataire fiable\nprêt à vous aider",
      icon: Icons.handshake_outlined,
      backgroundColor: AppColors.primary,
      textColor: Colors.white,
      iconColor: Colors.white,
    ),
    OnboardingPage(
      title:
          "Demandez un service en quelques clics\net suivez-le en temps réel",
      icon: Icons.assignment_outlined,
      backgroundColor: AppColors.buttonYellow,
      textColor: AppColors.darkGreen,
      iconColor: AppColors.darkGreen,
    ),
    OnboardingPage(
      title:
          "Bénéficiez de prestations de qualité\npar des professionnels vérifiés",
      icon: Icons.verified_outlined,
      backgroundColor: Colors.white,
      textColor: AppColors.primary,
      iconColor: AppColors.primary,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _pageOffset = _pageController.page ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      );
    }
  }

  void _skipToEnd() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Arrière-plan avec effet de parallaxe
          ..._buildBackgroundLayers(size),

          // Contenu principal
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    final parallaxOffset = (index - _pageOffset) * 50;

                    return Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Icône avec animation de rotation et de scale
                          Transform.translate(
                            offset: Offset(parallaxOffset * 0.5, 0),
                            child: Transform.scale(
                              scale: 1 - (parallaxOffset.abs() * 0.001),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: size.width * 0.4,
                                height: size.width * 0.4,
                                decoration: BoxDecoration(
                                  color: page.iconColor.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: page.iconColor.withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  page.icon,
                                  size: size.width * 0.15,
                                  color: page.iconColor,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 60),

                          // Titre avec animation de fade et de translation
                          Transform.translate(
                            offset: Offset(parallaxOffset, 0),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity:
                                  1 -
                                  (parallaxOffset.abs() * 0.02).clamp(0.0, 1.0),
                              child: Text(
                                page.title,
                                style: TextStyle(
                                  color: page.textColor,
                                  fontSize: size.width * 0.045,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                  shadows:
                                      page.backgroundColor == AppColors.primary
                                      ? [
                                          Shadow(
                                            color: Colors.black.withOpacity(
                                              0.1,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Points indicateurs
                          if (index == _currentPage) _buildDotsIndicator(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Boutons de navigation
              Padding(
                padding: const EdgeInsets.all(30.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Bouton Skip (sauf dernière page)
                    if (_currentPage < _pages.length - 1)
                      TextButton(
                        onPressed: _skipToEnd,
                        child: Text(
                          'Passer',
                          style: TextStyle(
                            color: _pages[_currentPage].textColor.withOpacity(
                              0.7,
                            ),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 80),

                    // Bouton Suivant/Commencer
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pages[_currentPage].textColor,
                        foregroundColor: _pages[_currentPage].backgroundColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                        shadowColor: _pages[_currentPage].textColor.withOpacity(
                          0.3,
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'Commencer'
                            : 'Suivant',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBackgroundLayers(Size size) {
    return _pages.asMap().entries.map((entry) {
      final index = entry.key;
      final page = entry.value;
      final offset = (index - _pageOffset);
      final isActive = offset.abs() < 1;

      return AnimatedPositioned(
        duration: const Duration(milliseconds: 500),
        left: -offset * size.width * 0.8,
        top: 0,
        bottom: 0,
        width: size.width * 1.8,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                page.backgroundColor,
                page.backgroundColor.withOpacity(isActive ? 0.95 : 0.7),
              ],
            ),
          ),
          child: isActive ? _buildBackgroundPattern(page) : null,
        ),
      );
    }).toList();
  }

  Widget _buildBackgroundPattern(OnboardingPage page) {
    return Opacity(
      opacity: 0.05,
      child: CustomPaint(painter: _PatternPainter(color: page.textColor)),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: index == _currentPage ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: index == _currentPage
                ? _pages[_currentPage].textColor
                : _pages[_currentPage].textColor.withOpacity(0.3),
            borderRadius: BorderRadius.circular(5),
            boxShadow: index == _currentPage
                ? [
                    BoxShadow(
                      color: _pages[_currentPage].textColor.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class OnboardingPage {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;

  const OnboardingPage({
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
  });
}

class _PatternPainter extends CustomPainter {
  final Color color;

  _PatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    final step = 40.0;

    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        path.addOval(Rect.fromCircle(center: Offset(x, y), radius: 3));
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
