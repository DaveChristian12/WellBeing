import 'package:flutter/material.dart';
import '../widgets/navigation.dart';

class NutritionPage extends StatefulWidget {
  final String userId;

  const NutritionPage({super.key, required this.userId});

  @override
  _NutritionPageState createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  // Données nutritionnelles simulées
  Map<String, dynamic> nutritionData = {
    'calories': {'current': 1650, 'target': 1800, 'unit': 'kcal'},
    'proteins': {'current': 85, 'target': 120, 'unit': 'g'},
    'carbs': {'current': 180, 'target': 225, 'unit': 'g'},
    'fats': {'current': 45, 'target': 60, 'unit': 'g'},
    'water': {'current': 1.5, 'target': 2.5, 'unit': 'L'},
  };

  List<Map<String, dynamic>> todayMeals = [
    {
      'name': 'Petit-déjeuner',
      'time': '08:00',
      'calories': 350,
      'completed': true,
      'icon': Icons.wb_sunny,
      'color': Colors.orange,
    },
    {
      'name': 'Déjeuner',
      'time': '12:30',
      'calories': 650,
      'completed': true,
      'icon': Icons.lunch_dining,
      'color': Colors.blue,
    },
    {
      'name': 'Collation',
      'time': '16:00',
      'calories': 150,
      'completed': false,
      'icon': Icons.coffee,
      'color': Colors.brown,
    },
    {
      'name': 'Dîner',
      'time': '19:30',
      'calories': 500,
      'completed': false,
      'icon': Icons.dinner_dining,
      'color': Colors.purple,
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
            colors: [Colors.blue.withOpacity(0.1), Colors.white],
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
                    Icon(Icons.local_dining, color: Colors.green, size: 28),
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
                      'Suivi Nutritionnel',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Vos apports nutritionnels d\'aujourd\'hui',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Résumé nutritionnel
                      _buildNutritionSummary(),

                      SizedBox(height: 30),

                      // Repas du jour
                      _buildMealsSection(),

                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 2, // Index 2 pour la page Nutrition
      ),
    );
  }

  Widget _buildNutritionSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résumé Nutritionnel',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),

          // Grille des macronutriments
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              _buildNutrientCard(
                'Calories',
                nutritionData['calories'],
                Colors.red,
              ),
              _buildNutrientCard(
                'Protéines',
                nutritionData['proteins'],
                Colors.blue,
              ),
              _buildNutrientCard(
                'Glucides',
                nutritionData['carbs'],
                Colors.orange,
              ),
              _buildNutrientCard(
                'Lipides',
                nutritionData['fats'],
                Colors.purple,
              ),
            ],
          ),

          SizedBox(height: 15),

          // Hydratation
          _buildWaterCard(),
        ],
      ),
    );
  }

  Widget _buildNutrientCard(
    String name,
    Map<String, dynamic> data,
    Color color,
  ) {
    double percentage = (data['current'] / data['target'] * 100).clamp(0, 100);

    return Container(
      padding: EdgeInsets.all(15),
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
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: 8),
              Text(
                name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            '${data['current']} / ${data['target']} ${data['unit']}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
          SizedBox(height: 5),
          Text(
            '${percentage.toInt()}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterCard() {
    double waterPercentage = (nutritionData['water']['current'] /
            nutritionData['water']['target'] *
            100)
        .clamp(0, 100);
    int glassesConsumed = (nutritionData['water']['current'] / 0.25).round();
    int glassesTotal = (nutritionData['water']['target'] / 0.25).round();

    return Container(
      width: double.infinity,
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
              Icon(Icons.water_drop, color: Colors.blue, size: 24),
              SizedBox(width: 10),
              Text(
                'Hydratation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${nutritionData['water']['current']} / ${nutritionData['water']['target']} L',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              Text(
                '$glassesConsumed / $glassesTotal verres',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          SizedBox(height: 10),
          LinearProgressIndicator(
            value: waterPercentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            minHeight: 8,
          ),
          SizedBox(height: 10),
          Row(
            children: List.generate(glassesTotal, (index) {
              return Padding(
                padding: EdgeInsets.only(right: 5),
                child: Icon(
                  Icons.local_drink,
                  color:
                      index < glassesConsumed ? Colors.blue : Colors.grey[300],
                  size: 20,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMealsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Repas du jour',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: () {
                  // Logique pour ajouter un repas
                  _showAddMealDialog();
                },
                icon: Icon(Icons.add_circle, color: Colors.green, size: 28),
              ),
            ],
          ),
          SizedBox(height: 15),

          // Liste des repas
          ...todayMeals.map((meal) => _buildMealCard(meal)).toList(),
        ],
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color:
              meal['completed']
                  ? Colors.green.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icône du repas
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: meal['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(meal['icon'], color: meal['color'], size: 24),
          ),
          SizedBox(width: 15),

          // Informations du repas
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      meal['name'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (meal['completed'])
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  meal['time'],
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                SizedBox(height: 5),
                Text(
                  '${meal['calories']} kcal',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: meal['color'],
                  ),
                ),
              ],
            ),
          ),

          // Bouton d'action
          IconButton(
            onPressed: () {
              if (meal['completed']) {
                _showMealDetails(meal);
              } else {
                _showAddFoodDialog(meal);
              }
            },
            icon: Icon(
              meal['completed'] ? Icons.visibility : Icons.add,
              color: meal['completed'] ? Colors.grey[600] : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddMealDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String mealName = '';
        String mealTime = '';

        return AlertDialog(
          title: Text('Ajouter un repas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Nom du repas',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  mealName = value;
                },
              ),
              SizedBox(height: 15),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Heure (ex: 14:30)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  mealTime = value;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (mealName.isNotEmpty && mealTime.isNotEmpty) {
                  setState(() {
                    todayMeals.add({
                      'name': mealName,
                      'time': mealTime,
                      'calories': 0,
                      'completed': false,
                      'icon': Icons.restaurant,
                      'color': Colors.green,
                    });
                  });
                  Navigator.of(context).pop();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text('Ajouter', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAddFoodDialog(Map<String, dynamic> meal) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Ajouter des aliments - ${meal['name']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Fonctionnalité en développement'),
              SizedBox(height: 15),
              Text(
                'Vous pourrez bientôt ajouter des aliments et calculer automatiquement les valeurs nutritionnelles.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  meal['completed'] = true;
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text(
                'Marquer comme terminé',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showMealDetails(Map<String, dynamic> meal) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Détails - ${meal['name']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Heure: ${meal['time']}'),
              SizedBox(height: 10),
              Text('Calories: ${meal['calories']} kcal'),
              SizedBox(height: 10),
              Text('Status: Terminé ✅'),
              SizedBox(height: 15),
              Text('Détails nutritionnels complets bientôt disponibles.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  meal['completed'] = false;
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text('Modifier', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
