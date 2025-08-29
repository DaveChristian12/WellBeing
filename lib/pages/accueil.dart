import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/navigation.dart';
import '../pages/nutrition.dart';
import '../pages/recette.dart';
import '../pages/jeune.dart';
import '../pages/courses.dart';

class AccueilPage extends StatefulWidget {
  final String userId;

  const AccueilPage({super.key, required this.userId});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Controller pour le carousel des menus
  late PageController _pageController;
  late Timer _timer;
  int _currentMenuIndex = 0;

  // Liste des menus pour le carousel
  final List<Map<String, String>> _menus = [
    {
      'name': 'Menu Culturel',
      'image': 'assets/saumon.jpg',
      'description': 'Plat traditionnel camerounais',
    },
    {
      'name': 'Menu Équilibré IA',
      'image': 'assets/s.jpeg',
      'description': 'Généré par intelligence artificielle',
    },
    {
      'name': 'Menu Végétarien',
      'image': 'assets/ndole.jpeg',
      'description': 'Riche en légumes et protéines',
    },
    {
      'name': 'Menu Fitness',
      'image': 'assets/fitness.jpeg',
      'description': 'Pour sportifs et actifs',
    },
  ];

  @override
  void initState() {
    super.initState();

    // Animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    // Page controller pour le carousel
    _pageController = PageController();

    // Timer pour auto-scroll du carousel
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentMenuIndex < _menus.length - 1) {
        _currentMenuIndex++;
      } else {
        _currentMenuIndex = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentMenuIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildHeader(),
                      _buildMenuCarousel(),
                      _buildCategoriesSection(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 0,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3F51B5), Color(0xFF9C27B0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Image.asset(
              'assets/logo.png',
              width: 40,
              height: 40,
              errorBuilder:
                  (context, error, stackTrace) => Icon(
                    Icons.health_and_safety,
                    color: Colors.indigo.shade800,
                    size: 32,
                  ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue !',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'WellBeing',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE1BEE7),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCarousel() {
    return Container(
      margin: const EdgeInsets.all(20),
      height: 220,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _menus.length,
              onPageChanged: (index) {
                setState(() {
                  _currentMenuIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final menu = _menus[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF5C6BC0),
                        const Color(0xFF7986CB),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3F51B5).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Stack(
                            children: [
                              Image.asset(
                                menu['image']!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF5C6BC0),
                                          Color(0xFF7986CB),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.restaurant_menu,
                                      color: Colors.white,
                                      size: 80,
                                    ),
                                  );
                                },
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.2),
                                      Colors.black.withOpacity(0.5),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: -20,
                          top: -20,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          left: -30,
                          bottom: -30,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE1BEE7).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  menu['name']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(1, 1),
                                        blurRadius: 3,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  menu['description']!,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 13,
                                    shadows: const [
                                      Shadow(
                                        offset: Offset(1, 1),
                                        blurRadius: 2,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _menus.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentMenuIndex == index ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color:
                      _currentMenuIndex == index
                          ? const Color(0xFF3F51B5)
                          : const Color(0xFFE1BEE7),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Catégories',
                style: TextStyle(
                  color: Color(0xFF3F51B5),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.more_horiz, color: const Color(0xFF9C27B0)),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              double availableWidth = constraints.maxWidth;
              double itemWidth = (availableWidth - (3 * 12)) / 4;

              return Wrap(
                spacing: 12,
                runSpacing: 15,
                children: [
                  _buildCategoryItem(
                    'Nutrition',
                    Icons.restaurant,
                    const Color(0xFF3F51B5),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Recettes',
                    Icons.menu_book,
                    const Color(0xFF5C6BC0),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Rapide',
                    Icons.flash_on,
                    const Color(0xFFBA68C8),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Favoris',
                    Icons.star,
                    const Color(0xFF8E24AA),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Jeûne',
                    Icons.favorite,
                    const Color(0xFF3F51B5),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Desserts',
                    Icons.cake,
                    const Color(0xFF5C6BC0),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Fruits',
                    Icons.eco,
                    const Color(0xFFBA68C8),
                    itemWidth,
                  ),
                  _buildCategoryItem(
                    'Courses',
                    Icons.shopping_cart,
                    const Color(0xFF8E24AA),
                    itemWidth,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(
    String title,
    IconData icon,
    Color color,
    double width,
  ) {
    return GestureDetector(
      onTap: () {
        if (title == 'Nutrition') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => NutritionPage(userId: widget.userId),
            ),
          );
        } else if (title == 'Recettes') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => RecettePage(userId: widget.userId),
            ),
          );
        } else if (title == 'Desserts') {
          // Navigation vers la page de recettes avec filtrage sur "Dessert"
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (context) => RecettePage(
                    userId: widget.userId,
                    initialCategory:
                        'Dessert', // Paramètre pour filtrer les desserts
                  ),
            ),
          );
        } else if (title == 'Jeûne') {
          // Navigation vers la nouvelle page de jeûne
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => JeunePage(userId: widget.userId),
            ),
          );
        } else if (title == 'Courses') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => CoursesPage(userId: widget.userId),
            ),
          );
        } else {
          _showFeatureDialog(title);
        }
      },
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: width * 0.7,
              height: width * 0.7,
              constraints: const BoxConstraints(
                minWidth: 45,
                minHeight: 45,
                maxWidth: 60,
                maxHeight: 60,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: color.withOpacity(0.1), width: 1),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: width,
              child: Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF3F51B5),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureDialog(String featureName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.info_outline, color: const Color(0xFF3F51B5)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  featureName,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF3F51B5),
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Cette fonctionnalité sera bientôt disponible !\n\nRestez connecté pour découvrir toutes nos nouveautés.',
            style: TextStyle(color: Color(0xFF424242)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF3F51B5).withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'D\'accord',
                style: TextStyle(
                  color: Color(0xFF3F51B5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
