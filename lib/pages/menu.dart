import 'package:flutter/material.dart';
import '../widgets/navigation.dart';
import '../services/gemini_service.dart';

class MenuPage extends StatefulWidget {
  final String userId;

  const MenuPage({super.key, required this.userId});

  @override
  _MenuPageState createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final GeminiService _geminiService = GeminiService();
  bool _isLoading = false;
  List<Map<String, dynamic>> menus = [
    {
      'title': 'Menu Équilibré',
      'description': 'Menu généré par l\'IA selon vos besoins nutritionnels',
      'calories': '1800 kcal',
      'type': 'Recommandé',
      'icon': Icons.psychology,
      'color': Colors.green,
    },
    {
      'title': 'Menu Protéiné',
      'description': 'Riche en protéines pour la musculation',
      'calories': '2200 kcal',
      'type': 'Sport',
      'icon': Icons.fitness_center,
      'color': Colors.orange,
    },
    {
      'title': 'Menu Végétarien',
      'description': 'Options végétales équilibrées',
      'calories': '1600 kcal',
      'type': 'Végétarien',
      'icon': Icons.eco,
      'color': Colors.green[700]!,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.withOpacity(0.1), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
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
                        color: Colors.green,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.restaurant_menu, color: Colors.green, size: 28),
                  ],
                ),
              ),

              // Titre de la page
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vos Menus',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Menus personnalisés générés par l\'IA',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // Bouton Générer nouveau menu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: ElevatedButton(
                  onPressed: () {
                    _showGenerateMenuDialog();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Générer un nouveau menu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 3,
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Liste des menus
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  itemCount: menus.length,
                  itemBuilder: (context, index) {
                    return _buildMenuCard(menus[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 1, // Index 1 pour la page Menu
      ),
    );
  }

  Widget _buildMenuCard(Map<String, dynamic> menu) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: menu['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(menu['icon'], color: menu['color'], size: 24),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu['title'],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      menu['description'],
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: menu['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  menu['type'],
                  style: TextStyle(
                    color: menu['color'],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                menu['calories'],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          SizedBox(height: 15),

          ElevatedButton(
            onPressed: () {
              _showMenuDetails(menu);
            },
            child: Text(
              'Voir le détail',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: menu['color'],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateMenuDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Générer un nouveau menu'),
          content: Text(
            'L\'IA va créer un menu personnalisé selon vos préférences et besoins nutritionnels.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _generateNewMenu();
              },
              child: Text('Générer', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        );
      },
    );
  }

  void _generateNewMenu() async {
    setState(() => _isLoading = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Génération d\'un nouveau menu...'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final prompt =
          "Génère un menu équilibré en français avec un titre, une description courte, un nombre de calories, et un type de menu (ex: équilibré, sportif, végétarien).";
      String result = await _geminiService.generateMenu(prompt);

      // Extraction simple du contenu
      final newMenu = {
        'title': 'Menu IA',
        'description':
            result.length > 120 ? result.substring(0, 120) + '...' : result,
        'calories': 'Non spécifié',
        'type': 'IA',
        'icon': Icons.auto_awesome,
        'color': Colors.blueAccent,
      };

      setState(() {
        menus.insert(0, newMenu); // Ajouter en haut de la liste
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showMenuDetails(Map<String, dynamic> menu) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(menu['title']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Description: ${menu['description']}'),
              SizedBox(height: 10),
              Text('Calories: ${menu['calories']}'),
              SizedBox(height: 10),
              Text('Type: ${menu['type']}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Fermer', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }
}
