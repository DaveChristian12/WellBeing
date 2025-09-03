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
  final TextEditingController _startFastingController = TextEditingController();
  final TextEditingController _endFastingController = TextEditingController();

  // Variables pour la logique multi-étapes
  int currentStep = 0;
  final int totalSteps = 4;

  // Données du formulaire
  List<String> selectedPreferences = [];
  String? selectedFastingType;
  TimeOfDay? startFastingTime;
  TimeOfDay? endFastingTime;
  Map<String, dynamic> nutritionResults = {};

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

  // Méthodes pour la navigation entre les étapes
  void _nextStep() {
    if (currentStep < totalSteps - 1) {
      setState(() {
        currentStep++;
      });
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    }
  }

  void _calculateNutritionPlan() async {
    // Simuler le calcul basé sur les données collectées
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      nutritionResults = {
        'preferences': selectedPreferences,
        'fasting_type': selectedFastingType,
        'start_fasting': startFastingTime?.format(context),
        'end_fasting': endFastingTime?.format(context),
        'bmi': _calculateBMI(),
        'recommended_calories': _getRecommendedCalories(),
        'meal_plan': _generateMealPlan(),
      };
    });
  }

  int _getRecommendedCalories() {
    double bmi = _calculateBMI();
    int baseCalories = 2000;

    if (bmi < 18.5) {
      baseCalories += 300; // Augmenter pour prendre du poids
    } else if (bmi > 25) {
      baseCalories -= 300; // Réduire pour perdre du poids
    }

    return baseCalories;
  }

  List<Map<String, String>> _generateMealPlan() {
    // Plan de repas basé sur les préférences
    List<Map<String, String>> meals = [
      {'name': 'Petit-déjeuner équilibré', 'calories': '400'},
      {'name': 'Déjeuner nutritif', 'calories': '600'},
      {'name': 'Collation saine', 'calories': '200'},
      {'name': 'Dîner léger', 'calories': '500'},
    ];

    // Adapter selon les préférences
    if (selectedPreferences.contains('végétarien')) {
      meals =
          meals
              .map((meal) => {...meal, 'name': '${meal['name']} (végétarien)'})
              .toList();
    }

    return meals;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _startFastingController.dispose();
    _endFastingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                _buildAppBar(),
                _buildProgressIndicator(),
                Expanded(child: _buildCurrentStep()),
                _buildNavigationButtons(),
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

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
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
            'Analyse nutritionnelle grâce à l\'IA',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(totalSteps, (index) {
          return Container(
            width: (MediaQuery.of(context).size.width - 60) / totalSteps - 10,
            height: 6,
            decoration: BoxDecoration(
              color:
                  index <= currentStep ? Colors.indigo : Colors.indigo.shade100,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildPreferencesStep();
      case 1:
        return _buildFastingStep();
      case 2:
        return _buildBMIStep();
      case 3:
        return _buildResultsStep();
      default:
        return _buildPreferencesStep();
    }
  }

  Widget _buildPreferencesStep() {
    List<Map<String, dynamic>> preferences = [
      {'value': 'végétarien', 'label': 'Végétarien', 'icon': Icons.eco},
      {'value': 'sans gluten', 'label': 'Sans gluten', 'icon': Icons.grain},
      {
        'value': 'sans arachides',
        'label': 'Sans arachides',
        'icon': Icons.warning,
      },
      {'value': 'sans porc', 'label': 'Sans porc', 'icon': Icons.block},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Préférences alimentaires',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sélectionnez vos préférences alimentaires',
            style: TextStyle(fontSize: 16, color: Colors.indigo.shade600),
          ),
          const SizedBox(height: 30),
          ...preferences
              .map(
                (pref) => Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: CheckboxListTile(
                    value: selectedPreferences.contains(pref['value']),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          selectedPreferences.add(pref['value']);
                        } else {
                          selectedPreferences.remove(pref['value']);
                        }
                      });
                    },
                    title: Row(
                      children: [
                        Icon(pref['icon'], color: Colors.indigo),
                        const SizedBox(width: 12),
                        Text(pref['label']),
                      ],
                    ),
                    activeColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    tileColor: Colors.white,
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  Widget _buildFastingStep() {
    List<Map<String, dynamic>> fastingOptions = [
      {
        'value': 'quotidien',
        'label': 'Quotidien (40 jours)',
        'icon': Icons.calendar_today,
      },
      {
        'value': '1x_semaine',
        'label': '1x par semaine',
        'icon': Icons.calendar_view_week,
      },
      {
        'value': '2x_semaine',
        'label': '2x par semaine',
        'icon': Icons.calendar_view_month,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Programme de jeûne',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Veuillez choisir votre type de jeûne',
            style: TextStyle(fontSize: 16, color: Colors.indigo.shade600),
          ),
          const SizedBox(height: 30),
          ...fastingOptions
              .map(
                (option) => Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: RadioListTile<String>(
                    value: option['value'],
                    groupValue: selectedFastingType,
                    onChanged: (String? value) {
                      setState(() {
                        selectedFastingType = value;
                      });
                    },
                    title: Row(
                      children: [
                        Icon(option['icon'], color: Colors.indigo),
                        const SizedBox(width: 12),
                        Text(option['label']),
                      ],
                    ),
                    activeColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    tileColor: Colors.white,
                  ),
                ),
              )
              .toList(),
          const SizedBox(height: 30),
          if (selectedFastingType != null) ...[
            Text(
              'Horaires de jeûne',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.indigo.shade800,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: startFastingTime ?? TimeOfDay.now(),
                      );
                      if (picked != null) {
                        setState(() {
                          startFastingTime = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.play_arrow, color: Colors.indigo),
                              const SizedBox(width: 8),
                              Text('Début du jeûne'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            startFastingTime?.format(context) ?? 'Non défini',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color:
                                  startFastingTime != null
                                      ? Colors.indigo.shade700
                                      : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: endFastingTime ?? TimeOfDay.now(),
                      );
                      if (picked != null) {
                        setState(() {
                          endFastingTime = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.stop, color: Colors.indigo),
                              const SizedBox(width: 8),
                              Text('Fin du jeûne'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            endFastingTime?.format(context) ?? 'Non défini',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color:
                                  endFastingTime != null
                                      ? Colors.indigo.shade700
                                      : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBMIStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vos métriques',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Renseignez votre poids et votre taille',
            style: TextStyle(fontSize: 16, color: Colors.indigo.shade600),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      userData['weight'] =
                          double.tryParse(value) ?? userData['weight'];
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Poids (kg)',
                    prefixIcon: Icon(
                      Icons.monitor_weight_outlined,
                      color: Colors.indigo,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.indigo),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _heightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      userData['height'] =
                          double.tryParse(value) ?? userData['height'];
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Taille (cm)',
                    prefixIcon: Icon(Icons.height, color: Colors.indigo),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.indigo),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          _buildBMICard(),
        ],
      ),
    );
  }

  Widget _buildResultsStep() {
    if (nutritionResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Adaptation du menu',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cliquez sur le bouton ci-dessous pour adapter votre menu en fonction de vos préférences et métriques.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.indigo.shade600),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _calculateNutritionPlan,
              icon: const Icon(Icons.calculate, color: Colors.white),
              label: const Text(
                'Adapter le menu',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Votre plan nutritionnel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calories recommandées: ${nutritionResults['recommended_calories']} kcal/jour',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.indigo.shade700,
                  ),
                ),
                const SizedBox(height: 15),
                Text('IMC: ${nutritionResults['bmi'].toStringAsFixed(1)}'),
                if (selectedPreferences.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Préférences: ${selectedPreferences.join(', ')}'),
                ],
                if (selectedFastingType != null) ...[
                  const SizedBox(height: 10),
                  Text('Type de jeûne: $selectedFastingType'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Plan de repas suggéré',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade800,
            ),
          ),
          const SizedBox(height: 15),
          ...((nutritionResults['meal_plan'] as List<Map<String, String>>?) ??
                  [])
              .map(
                (meal) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.indigo.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.restaurant_menu, color: Colors.indigo),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          meal['name']!,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '${meal['calories']} kcal',
                        style: TextStyle(
                          color: Colors.indigo.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (currentStep > 0)
            ElevatedButton(
              onPressed: _previousStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.grey.shade700,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Précédent'),
            )
          else
            const SizedBox.shrink(),
          if (currentStep < totalSteps - 1)
            ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Suivant'),
            )
          else
            const SizedBox.shrink(),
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
          Text(
            'Votre IMC',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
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
}
