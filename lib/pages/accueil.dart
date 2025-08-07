import 'package:flutter/material.dart';
import '../widgets/navigation.dart';
// Import nécessaire pour les autres pages
import '../pages/nutrition.dart';
import '../pages/recette.dart';

class AccueilPage extends StatelessWidget {
  final String userId;

  const AccueilPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/accueil.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.4),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header avec logo WellBeing
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'WellBeing',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Titre et description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transformez votre alimentation\navec l\'intelligence artificielle.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Des menus personnalisés,\ndes recettes adaptées,\nune nutrition optimisée.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 40),

              // Grille des fonctionnalités
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.9,
                    children: [
                      // IA Personnalisée
                      _buildFeatureCard(
                        context,
                        title: 'IA\nPersonnalisée',
                        description:
                            'Menu équilibré\ngénéré automati-\nquement par l\'IA',
                        icon: Icons.psychology,
                        iconColor: Colors.blue,
                        onTap: () {
                          // Navigation vers IA Personnalisée
                          _showFeatureDialog(context, 'IA Personnalisée');
                        },
                      ),

                      // Suivi Nutritionnel
                      _buildFeatureCard(
                        context,
                        title: 'Suivi\nNutritionnel',
                        description:
                            'Calcul intelligent\nde vos apports et\nrecommandations\npersonnalisées',
                        icon: Icons.check_circle,
                        iconColor: Colors.green,
                        onTap: () {
                          // Navigation vers page Nutrition
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => NutritionPage(userId: userId),
                            ),
                          );
                        },
                      ),

                      // Recette Adaptée
                      _buildFeatureCard(
                        context,
                        title: 'Recette\nAdaptée',
                        description:
                            'Instruction détaillée\npour chaque plat\ngénéré par l\'IA',
                        icon: Icons.restaurant_menu,
                        iconColor: Colors.orange,
                        onTap: () {
                          // Navigation vers page Recettes
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecettePage(userId: userId),
                            ),
                          );
                        },
                      ),

                      // Liste des courses
                      _buildFeatureCard(
                        context,
                        title: 'Liste\nDes courses',
                        description:
                            'Génération automa-\ntique de vos ingré-\ndients avec export\nPDF',
                        icon: Icons.shopping_cart,
                        iconColor: Colors.blue,
                        onTap: () {
                          _showFeatureDialog(context, 'Liste des courses');
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: userId,
        currentIndex: 0, // Index 0 pour la page d'accueil
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icône
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),

            SizedBox(height: 15),

            // Titre
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.2,
              ),
            ),

            SizedBox(height: 8),

            // Description
            Expanded(
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureDialog(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(featureName),
          content: Text('Cette fonctionnalité sera bientôt disponible !'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }
}
