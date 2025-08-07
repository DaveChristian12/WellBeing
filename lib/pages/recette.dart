import 'package:flutter/material.dart';
import '../widgets/navigation.dart';

class RecettePage extends StatefulWidget {
  final String userId;

  const RecettePage({super.key, required this.userId});

  @override
  _RecettePageState createState() => _RecettePageState();
}

class _RecettePageState extends State<RecettePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> recettes = [
    {
      'title': 'Salade de Quinoa aux Légumes',
      'description': 'Une salade nutritive et colorée',
      'prepTime': '15 min',
      'cookTime': '20 min',
      'calories': 350,
      'difficulty': 'Facile',
      'image': 'assets/quinoa_salad.jpg',
      'category': 'Végétarien',
      'rating': 4.5,
      'ingredients': [
        '200g de quinoa',
        '1 courgette',
        '1 poivron rouge',
        '100g de tomates cerises',
        '50g de feta',
        'Huile d\'olive',
        'Jus de citron',
      ],
      'instructions': [
        'Rincer le quinoa et le cuire 15 minutes dans l\'eau bouillante',
        'Couper les légumes en dés',
        'Faire revenir les légumes dans l\'huile d\'olive',
        'Mélanger le quinoa avec les légumes',
        'Assaisonner avec le citron et la feta',
      ],
    },
    {
      'title': 'Saumon Grillé aux Herbes',
      'description': 'Poisson riche en oméga-3',
      'prepTime': '10 min',
      'cookTime': '12 min',
      'calories': 420,
      'difficulty': 'Moyen',
      'image': 'assets/grilled_salmon.jpg',
      'category': 'Poisson',
      'rating': 4.8,
      'ingredients': [
        '4 filets de saumon',
        'Thym frais',
        'Romarin',
        'Citron',
        'Huile d\'olive',
        'Sel, poivre',
      ],
      'instructions': [
        'Préchauffer le grill',
        'Mélanger les herbes avec l\'huile d\'olive',
        'Badigeonner le saumon avec ce mélange',
        'Griller 6 minutes de chaque côté',
        'Servir avec du citron',
      ],
    },
    {
      'title': 'Bowl de Légumes Rôtis',
      'description': 'Un mélange coloré de légumes de saison',
      'prepTime': '20 min',
      'cookTime': '30 min',
      'calories': 280,
      'difficulty': 'Facile',
      'image': 'assets/roasted_vegetables.jpg',
      'category': 'Végétarien',
      'rating': 4.3,
      'ingredients': [
        'Brocolis',
        'Patates douces',
        'Courgettes',
        'Poivrons',
        'Huile d\'olive',
        'Épices variées',
      ],
      'instructions': [
        'Préchauffer le four à 200°C',
        'Couper tous les légumes en morceaux',
        'Mélanger avec l\'huile et les épices',
        'Enfourner 30 minutes en remuant à mi-cuisson',
        'Servir chaud',
      ],
    },
  ];

  List<String> categories = [
    'Toutes',
    'Végétarien',
    'Poisson',
    'Viande',
    'Dessert',
  ];
  String selectedCategory = 'Toutes';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.withOpacity(0.1), Colors.white],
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
                    Icon(Icons.menu_book, color: Colors.green, size: 28),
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
                      'Recettes Adaptées',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Instructions détaillées générées par l\'IA',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Onglets
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.green,
                labelColor: Colors.green,
                unselectedLabelColor: Colors.grey,
                tabs: [Tab(text: 'Mes Recettes'), Tab(text: 'Générer')],
              ),

              // Contenu des onglets
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_buildRecettesTab(), _buildGenerateTab()],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 3, // Index 3 pour la page Recette
      ),
    );
  }

  Widget _buildRecettesTab() {
    List<Map<String, dynamic>> filteredRecettes =
        selectedCategory == 'Toutes'
            ? recettes
            : recettes.where((r) => r['category'] == selectedCategory).toList();

    return Column(
      children: [
        // Filtres par catégorie
        Container(
          height: 50,
          margin: EdgeInsets.symmetric(vertical: 15),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.only(right: 10),
                child: FilterChip(
                  label: Text(categories[index]),
                  selected: selectedCategory == categories[index],
                  onSelected: (selected) {
                    setState(() {
                      selectedCategory = categories[index];
                    });
                  },
                  selectedColor: Colors.green.withOpacity(0.2),
                  checkmarkColor: Colors.green,
                ),
              );
            },
          ),
        ),

        // Liste des recettes
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: filteredRecettes.length,
            itemBuilder: (context, index) {
              return _buildRecetteCard(filteredRecettes[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.psychology, size: 80, color: Colors.green),
          SizedBox(height: 20),
          Text(
            'Générer une nouvelle recette',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15),
          Text(
            'L\'IA va créer une recette personnalisée selon vos préférences alimentaires et vos objectifs nutritionnels.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              _showGenerateRecetteDialog();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              child: Text(
                'Générer une recette',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecetteCard(Map<String, dynamic> recette) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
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
          // Image placeholder
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              gradient: LinearGradient(
                colors: [
                  Colors.orange.withOpacity(0.3),
                  Colors.green.withOpacity(0.3),
                ],
              ),
            ),
            child: Center(
              child: Icon(Icons.restaurant, size: 50, color: Colors.white),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        recette['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        recette['category'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8),

                Text(
                  recette['description'],
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),

                SizedBox(height: 12),

                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      '${recette['prepTime']} + ${recette['cookTime']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    SizedBox(width: 15),
                    Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '${recette['calories']} kcal',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    SizedBox(width: 15),
                    Icon(Icons.star, size: 16, color: Colors.amber),
                    SizedBox(width: 4),
                    Text(
                      '${recette['rating']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),

                SizedBox(height: 15),

                ElevatedButton(
                  onPressed: () {
                    _showRecetteDetails(recette);
                  },
                  child: Text(
                    'Voir la recette',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateRecetteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Générer une recette'),
          content: Text(
            'L\'IA va créer une recette personnalisée selon vos préférences.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _generateNewRecette();
              },
              child: Text('Générer', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        );
      },
    );
  }

  void _generateNewRecette() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nouvelle recette en cours de génération...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showRecetteDetails(Map<String, dynamic> recette) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recette['title'],
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Ingrédients:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: 10),
                      ...recette['ingredients']
                          .map<Widget>(
                            (ingredient) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 2),
                              child: Text('• $ingredient'),
                            ),
                          )
                          .toList(),
                      SizedBox(height: 20),
                      Text(
                        'Instructions:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: 10),
                      ...recette['instructions']
                          .asMap()
                          .entries
                          .map<Widget>(
                            (entry) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Text('${entry.key + 1}. ${entry.value}'),
                            ),
                          )
                          .toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
