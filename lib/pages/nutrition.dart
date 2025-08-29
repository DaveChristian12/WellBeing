import 'package:flutter/material.dart';
import '../widgets/navigation.dart';

// CustomPainter pour le triangle de l'IMC
class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.indigo.shade900
          ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, size.height);
    path.lineTo(0, 0);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NutritionPage extends StatefulWidget {
  final String userId;
  final Map<String, dynamic>? adoptedMenu;

  const NutritionPage({super.key, required this.userId, this.adoptedMenu});

  @override
  _NutritionPageState createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  Map<String, dynamic> nutritionData = {
    'calories': {'current': 0.0, 'target': 2000, 'unit': 'kcal'},
    'proteins': {'current': 0.0, 'target': 150, 'unit': 'g'},
    'carbs': {'current': 0.0, 'target': 250, 'unit': 'g'},
    'fats': {'current': 0.0, 'target': 70, 'unit': 'g'},
  };

  Map<String, dynamic> userData = {'height': 175.0, 'weight': 70.0};
  List<Map<String, dynamic>> todayMeals = [];
  Map<String, dynamic>? adoptedMenu;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _heightController.text = userData['height'].toString();
    _weightController.text = userData['weight'].toString();

    adoptedMenu = widget.adoptedMenu;
    if (adoptedMenu != null) {
      _integrateAdoptedMenu(adoptedMenu!);
    } else {
      _loadDefaultMeals();
    }
    _updateNutritionSummary();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _fadeController.forward();
    _slideController.forward();
  }

  void _loadDefaultMeals() {
    // Repas par défaut si aucun menu n'est adopté
  }

  void _integrateAdoptedMenu(Map<String, dynamic> menu) {
    setState(() {
      todayMeals.clear();
      for (var meal in menu['meals']) {
        String caloriesStr = meal['calories'].toString().replaceAll(
          RegExp(r'[^0-9.]'),
          '',
        );
        double calories = double.tryParse(caloriesStr) ?? 0;
        double proteins = calories * 0.15 / 4;
        double carbs = calories * 0.55 / 4;
        double fats = calories * 0.30 / 9;

        todayMeals.add({
          'name': meal['name'],
          'time': 'N/A',
          'calories': calories,
          'proteins': proteins,
          'carbs': carbs,
          'fats': fats,
          'completed': false,
          'icon': Icons.restaurant_menu,
          'color': Colors.indigo,
          'source': 'menu',
        });
      }
    });
  }

  void _updateNutritionSummary() {
    double totalCalories = 0, totalProteins = 0, totalCarbs = 0, totalFats = 0;
    for (var meal in todayMeals) {
      if (meal['completed']) {
        totalCalories += meal['calories'];
        totalProteins += meal['proteins'];
        totalCarbs += meal['carbs'];
        totalFats += meal['fats'];
      }
    }
    setState(() {
      nutritionData['calories']['current'] = totalCalories;
      nutritionData['proteins']['current'] = totalProteins;
      nutritionData['carbs']['current'] = totalCarbs;
      nutritionData['fats']['current'] = totalFats;
    });
  }

  double _calculateBMI() {
    if (userData['height'] <= 0) return 0;
    double h = userData['height'] / 100;
    return userData['weight'] / (h * h);
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Maigreur';
    if (bmi < 25) return 'Poids normal';
    if (bmi < 30) return 'Surpoids';
    return 'Obésité';
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.blue.shade300;
    if (bmi < 25) return Colors.indigo.shade300;
    if (bmi < 30) return Colors.purple.shade300;
    return Colors.red.shade400;
  }

  String _getBMIRecommendation(double bmi) {
    if (bmi < 18.5) return 'Consultez un professionnel pour un régime adapté.';
    if (bmi < 25)
      return 'Excellent ! Maintenez ce cap avec une alimentation saine.';
    if (bmi < 30) return 'La pratique du sport est vivement conseillée.';
    return 'Un suivi médical et une activité physique sont recommandés.';
  }

  void _markMealAsCompleted(Map<String, dynamic> meal) {
    setState(() => meal['completed'] = !meal['completed']);
    _updateNutritionSummary();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50, // Fond légèrement coloré
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 150.0,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    title: _buildModernHeader(),
                    background: Container(color: Colors.transparent),
                  ),
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    if (adoptedMenu != null) _buildAdoptedMenuBanner(),
                    _buildNutritionSummary(),
                    const SizedBox(height: 30),
                    _buildBMICard(),
                    const SizedBox(height: 30),
                    _buildMealsSection(),
                    const SizedBox(height: 100),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 2,
      ),
    );
  }

  Widget _buildModernHeader() {
    return Row(
      children: [
        Image.asset(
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
        const SizedBox(width: 12),
        Text(
          'WellBeing',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.indigo.shade900,
          ),
        ),
      ],
    );
  }

  Widget _buildAdoptedMenuBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo, Colors.purple.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Menu du jour adopté :',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                Text(
                  adoptedMenu!['title'],
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résumé Nutritionnel',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3,
            children: [
              _buildEnhancedNutrientCard(
                'Calories',
                nutritionData['calories'],
                Colors.blue.shade400,
                Icons.local_fire_department,
              ),
              _buildEnhancedNutrientCard(
                'Protéines',
                nutritionData['proteins'],
                Colors.purple.shade400,
                Icons.fitness_center,
              ),
              _buildEnhancedNutrientCard(
                'Glucides',
                nutritionData['carbs'],
                Colors.pink.shade400,
                Icons.grain,
              ),
              _buildEnhancedNutrientCard(
                'Lipides',
                nutritionData['fats'],
                Colors.teal.shade400,
                Icons.opacity,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedNutrientCard(
    String name,
    Map<String, dynamic> data,
    Color color,
    IconData icon,
  ) {
    double percentage =
        data['target'] > 0
            ? (data['current'] / data['target']).clamp(0.0, 1.0)
            : 0.0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(
                '${(percentage * 100).toInt()}%',
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${data['current'].toStringAsFixed(0)} / ${data['target']} ${data['unit']}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBMICard() {
    double bmi = _calculateBMI();
    String category = _getBMICategory(bmi);
    Color bmiColor = _getBMIColor(bmi);
    String recommendation = _getBMIRecommendation(bmi);
    double bmiPosition = ((bmi.clamp(15, 40) - 15) / (40 - 15)).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Votre IMC',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
              IconButton(
                onPressed: _showEditBMIDialog,
                icon: Icon(Icons.edit_note, color: Colors.grey[600]),
                tooltip: 'Modifier poids et taille',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: bmiColor,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('kg/m²', style: TextStyle(color: Colors.grey.shade700)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: bmiColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: bmiColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.shade300,
                          Colors.indigo.shade300,
                          Colors.purple.shade300,
                          Colors.red.shade300,
                        ],
                        stops: const [0.0, 0.4, 0.7, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth * bmiPosition - 6,
                    top: -6,
                    child: CustomPaint(
                      size: const Size(12, 6),
                      painter: TrianglePainter(),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.indigo.shade700,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    recommendation,
                    style: TextStyle(
                      color: Colors.indigo.shade800,
                      fontSize: 13,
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

  void _showEditBMIDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Mettre à jour vos données'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Poids (kg)',
                  prefixIcon: const Icon(Icons.monitor_weight_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Taille (cm)',
                  prefixIcon: const Icon(Icons.height),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  userData['weight'] =
                      double.tryParse(_weightController.text) ??
                      userData['weight'];
                  userData['height'] =
                      double.tryParse(_heightController.text) ??
                      userData['height'];
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              child: const Text(
                'Enregistrer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMealsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Repas du jour',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 16),
          if (todayMeals.isEmpty)
            const Text("Aucun repas planifié.")
          else
            ListView.separated(
              itemCount: todayMeals.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder:
                  (context, index) => _buildMealCard(todayMeals[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    Color mealColor = (meal['color'] ?? Colors.indigo) as Color;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mealColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(meal['icon'], color: mealColor, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal['name'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.indigo.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(meal['calories'] as num).toInt()} kcal',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              meal['completed']
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: meal['completed'] ? Colors.indigo : Colors.grey.shade300,
              size: 28,
            ),
            onPressed: () => _markMealAsCompleted(meal),
          ),
        ],
      ),
    );
  }
}
