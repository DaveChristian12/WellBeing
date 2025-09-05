import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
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
  late AnimationController _stepTransitionController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _stepOpacityAnimation;
  late Animation<Offset> _stepSlideAnimation;

  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  // Variables pour la logique multi-étapes
  int currentStep = 0;
  final int totalSteps = 4;
  bool isLoading = false;

  Map<String, dynamic> formData = {
    'preferences': <String>[],
    'fasting_type': null,
    'start_fasting': null,
    'end_fasting': null,
    'weight': 70.0,
    'height': 175.0,
  };

  Map<String, dynamic> nutritionResults = {};

  Map<String, dynamic> nutritionData = {
    'calories': {'current': 0.0, 'target': 2000, 'unit': 'kcal'},
    'proteins': {'current': 0.0, 'target': 150, 'unit': 'g'},
    'carbs': {'current': 0.0, 'target': 250, 'unit': 'g'},
    'fats': {'current': 0.0, 'target': 70, 'unit': 'g'},
  };

  List<Map<String, dynamic>> todayMeals = [];
  Map<String, dynamic>? adoptedMenu;

  List<Map<String, dynamic>> recipes =
      []; // Nouvelle variable pour stocker les recettes

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeData();
    recipes = []; // Initialiser la liste des recettes
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _stepTransitionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _stepOpacityAnimation = CurvedAnimation(
      parent: _stepTransitionController,
      curve: Curves.easeInOut,
    );
    _stepSlideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _stepTransitionController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Démarrer les animations d'entrée
    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
      _slideController.forward();
      _stepTransitionController.forward();
    });
  }

  void _initializeData() {
    // Initialiser les contrôleurs avec les valeurs par défaut
    _heightController.text = formData['height'].toString();
    _weightController.text = formData['weight'].toString();

    // Gérer le menu adopté si présent
    adoptedMenu = widget.adoptedMenu;
    if (adoptedMenu != null) {
      _integrateAdoptedMenu(adoptedMenu!);
    }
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

  double _calculateBMI() {
    if (formData['height'] <= 0) return 0;
    double h = formData['height'] / 100;
    return formData['weight'] / (h * h);
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Maigreur';
    if (bmi < 25) return 'Poids normal';
    if (bmi < 30) return 'Surpoids';
    return 'Obésité';
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.blue.shade400;
    if (bmi < 25) return Colors.indigo.shade400;
    if (bmi < 30) return Colors.purple.shade400;
    return Colors.red.shade400;
  }

  String _getBMIRecommendation(double bmi) {
    if (bmi < 18.5) return 'Consultez un professionnel pour un régime adapté.';
    if (bmi < 25)
      return 'Excellent ! Maintenez ce cap avec une alimentation saine.';
    if (bmi < 30) return 'La pratique du sport est vivement conseillée.';
    return 'Un suivi médical et une activité physique sont recommandés.';
  }

  // Méthodes pour la navigation avec animations
  void _nextStep() {
    if (currentStep < totalSteps - 1) {
      _stepTransitionController.reset();
      setState(() {
        currentStep++;
      });
      _stepTransitionController.forward();
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      _stepTransitionController.reset();
      setState(() {
        currentStep--;
      });
      _stepTransitionController.forward();
    }
  }

  // Adaptation du menu selon les données collectées - comme dans le HTML
  Future<void> _adaptMenu() async {
    setState(() {
      isLoading = true;
    });

    // Simuler l'appel API avec les données collectées
    await Future.delayed(const Duration(seconds: 2));

    double bmi = _calculateBMI();
    int recommendedCalories = _calculateRecommendedCalories(bmi);
    List<Map<String, String>> mealSuggestions = _generatePersonalizedMeals();

    // Préparer la liste des plats pour l'API
    List<String> plats = mealSuggestions.map((meal) => meal['name']!).toList();

    // Appeler l'API /recettes
    try {
      final response = await http.post(
        Uri.parse('https://app-web-wellbeing-3.onrender.com/api/recettes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'plats': plats}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            recipes = List<Map<String, dynamic>>.from(data['recettes']);
          });
        } else {
          _showErrorDialog('Erreur API: ${data['error']}');
          setState(() {
            recipes =
                plats
                    .map(
                      (plat) => {
                        'name': plat,
                        'ingredients': 'N/A',
                        'steps': 'N/A',
                        'tips': 'N/A',
                        'recette': 'Erreur: Aucune recette disponible.',
                        'temps_preparation': 'N/A',
                        'temps_cuisson': 'N/A',
                        'difficulte': 'N/A',
                        'conseils': '',
                      },
                    )
                    .toList();
          });
        }
      } else {
        _showErrorDialog('Erreur HTTP: ${response.statusCode}');
        setState(() {
          recipes =
              plats
                  .map(
                    (plat) => {
                      'name': plat,
                      'ingredients': 'N/A',
                      'steps': 'N/A',
                      'tips': 'N/A',
                      'recette':
                          'Erreur: Impossible de récupérer les recettes.',
                      'temps_preparation': 'N/A',
                      'temps_cuisson': 'N/A',
                      'difficulte': 'N/A',
                      'conseils': '',
                    },
                  )
                  .toList();
        });
      }
    } catch (e) {
      _showErrorDialog('Exception lors de l\'appel API: $e');
      setState(() {
        recipes =
            plats
                .map(
                  (plat) => {
                    'name': plat,
                    'ingredients': 'N/A',
                    'steps': 'N/A',
                    'tips': 'N/A',
                    'recette': 'Erreur: Connexion au serveur échouée.',
                    'temps_preparation': 'N/A',
                    'temps_cuisson': 'N/A',
                    'difficulte': 'N/A',
                    'conseils': '',
                  },
                )
                .toList();
      });
    }

    setState(() {
      nutritionResults = {
        'success': true,
        'user_data': {
          'preferences': formData['preferences'],
          'fasting_type': formData['fasting_type'],
          'start_fasting': formData['start_fasting']?.format(context),
          'end_fasting': formData['end_fasting']?.format(context),
          'weight': formData['weight'],
          'height': formData['height'],
          'bmi': bmi,
        },
        'nutrition_plan': {
          'daily_calories': recommendedCalories,
          'protein_target': (recommendedCalories * 0.15 / 4).round(),
          'carbs_target': (recommendedCalories * 0.55 / 4).round(),
          'fats_target': (recommendedCalories * 0.30 / 9).round(),
        },
        'meal_suggestions': mealSuggestions,
        'recommendations': _generateRecommendations(bmi),
      };
      isLoading = false;
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Erreur'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  int _calculateRecommendedCalories(double bmi) {
    int baseCalories = 2000;

    // Ajustement selon l'IMC
    if (bmi < 18.5) {
      baseCalories += 300; // Augmenter pour prendre du poids
    } else if (bmi > 25) {
      baseCalories -= 300; // Réduire pour perdre du poids
    }

    // Ajustement selon le type de jeûne
    if (formData['fasting_type'] == 'quotidien') {
      baseCalories -= 200; // Réduction pour jeûne quotidien
    }

    return baseCalories;
  }

  List<Map<String, String>> _generatePersonalizedMeals() {
    List<Map<String, String>> meals = [
      {'name': 'Achu soup', 'calories': '400', 'time': '07:00'},
      {
        'name': 'Brochette de bœuf et manioc',
        'calories': '600',
        'time': '12:30',
      },
      {'name': 'Eru et waterfufu', 'calories': '200', 'time': '16:00'},
      {'name': 'Haricots rouges et maïs', 'calories': '500', 'time': '19:30'},
      {'name': 'Ndolé et plantains', 'calories': '400', 'time': '07:00'},
      {'name': 'Poulet DG', 'calories': '600', 'time': '12:30'},
      {'name': 'Riz sauce tomate', 'calories': '200', 'time': '16:00'},
      {'name': 'Soupe de gombo', 'calories': '500', 'time': '19:30'},
      {'name': 'Taro sauce jaune', 'calories': '400', 'time': '07:00'},
      {'name': 'soupe de pomme de terre', 'calories': '600', 'time': '12:30'},
    ];

    // Adapter selon les préférences
    List<String> preferences = List<String>.from(formData['preferences']);

    if (preferences.contains('végétarien')) {
      meals =
          meals
              .map((meal) => {...meal, 'name': '${meal['name']} (végétarien)'})
              .toList();
    }

    if (preferences.contains('sans gluten')) {
      meals =
          meals
              .map((meal) => {...meal, 'name': '${meal['name']} (sans gluten)'})
              .toList();
    }

    return meals;
  }

  List<String> _generateRecommendations(double bmi) {
    List<String> recommendations = [];

    if (bmi < 18.5) {
      recommendations.addAll([
        'Augmentez votre apport calorique progressivement',
        'Consultez un nutritionniste pour un suivi personnalisé',
        'Privilégiez les aliments riches en nutriments',
      ]);
    } else if (bmi > 25) {
      recommendations.addAll([
        'Réduisez les portions et privilégiez les légumes',
        'Augmentez votre activité physique',
        'Évitez les aliments ultra-transformés',
      ]);
    } else {
      recommendations.addAll([
        'Maintenez vos habitudes alimentaires actuelles',
        'Continuez une activité physique régulière',
        'Hydratez-vous suffisamment',
      ]);
    }

    // Ajout selon les préférences de jeûne
    if (formData['fasting_type'] != null) {
      recommendations.add(
        'Respectez vos horaires de jeûne pour des résultats optimaux',
      );
    }

    return recommendations;
  }

  Future<void> _generatePDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(16),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Recettes Personnalisées - WellBeing',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            ...recipes
                .map(
                  (recipe) => pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        recipe['name'],
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text('Ingrédients: ${recipe['ingredients'] ?? 'N/A'}'),
                      pw.Text(
                        'Étapes de préparation: ${recipe['steps'] ?? 'N/A'}',
                      ),
                      pw.Text(
                        'Astuces de dégustation: ${recipe['tips'] ?? 'N/A'}',
                      ),
                      pw.Text('Préparation: ${recipe['recette'] ?? 'N/A'}'),
                      pw.Text(
                        'Temps de préparation: ${recipe['temps_preparation'] ?? 'N/A'}',
                      ),
                      pw.Text(
                        'Temps de cuisson: ${recipe['temps_cuisson'] ?? 'N/A'}',
                      ),
                      pw.Text('Difficulté: ${recipe['difficulte'] ?? 'N/A'}'),
                      pw.SizedBox(height: 20),
                    ],
                  ),
                )
                .toList(),
          ];
        },
      ),
    );

    // Sauvegarder le PDF
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/recettes_wellbeing.pdf');
    await file.writeAsBytes(await pdf.save());

    // Ouvrir le fichier PDF
    await OpenFile.open(file.path);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _stepTransitionController.dispose();
    _heightController.dispose();
    _weightController.dispose();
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
                Expanded(
                  child: FadeTransition(
                    opacity: _stepOpacityAnimation,
                    child: SlideTransition(
                      position: _stepSlideAnimation,
                      child: _buildCurrentStep(),
                    ),
                  ),
                ),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.indigo.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset('assets/logo.png', width: 32, height: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Analyse nutritionnelle grâce à l\'IA',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: List.generate(totalSteps, (index) {
          bool isActive = index <= currentStep;
          bool isCurrent = index == currentStep;

          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? Colors.indigo : Colors.indigo.shade200,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow:
                      isCurrent
                          ? [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                          : null,
                ),
              ),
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
        'icon': Icons.warning_amber,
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
          Center(
            child: Column(
              children:
                  preferences
                      .map(
                        (pref) => Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  (formData['preferences'] as List<String>)
                                          .contains(pref['value'])
                                      ? Colors.indigo
                                      : Colors.indigo.shade100,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.indigo.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: CheckboxListTile(
                            value: (formData['preferences'] as List<String>)
                                .contains(pref['value']),
                            onChanged: (bool? value) {
                              setState(() {
                                List<String> currentPrefs = List<String>.from(
                                  formData['preferences'],
                                );
                                if (value == true) {
                                  currentPrefs.add(pref['value']);
                                } else {
                                  currentPrefs.remove(pref['value']);
                                }
                                formData['preferences'] = currentPrefs;
                              });
                            },
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    pref['icon'],
                                    color: Colors.indigo,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  pref['label'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            activeColor: Colors.indigo,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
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
          Center(
            child: Column(
              children:
                  fastingOptions
                      .map(
                        (option) => Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  formData['fasting_type'] == option['value']
                                      ? Colors.indigo
                                      : Colors.indigo.shade100,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.indigo.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: RadioListTile<String>(
                            value: option['value'],
                            groupValue: formData['fasting_type'],
                            onChanged: (String? value) {
                              setState(() {
                                formData['fasting_type'] = value;
                              });
                            },
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    option['icon'],
                                    color: Colors.indigo,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  option['label'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            activeColor: Colors.indigo,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          const SizedBox(height: 30),
          if (formData['fasting_type'] != null) ...[
            Text(
              'Horaires de jeûne',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.indigo.shade800,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime:
                                formData['start_fasting'] ?? TimeOfDay.now(),
                          );
                          if (picked != null) {
                            setState(() {
                              formData['start_fasting'] = picked;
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
                                  Icon(
                                    Icons.play_arrow,
                                    color: Colors.indigo,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Début du jeûne',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.indigo.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                formData['start_fasting']?.format(context) ??
                                    'Non défini',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      formData['start_fasting'] != null
                                          ? Colors.indigo.shade900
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
                            initialTime:
                                formData['end_fasting'] ?? TimeOfDay.now(),
                          );
                          if (picked != null) {
                            setState(() {
                              formData['end_fasting'] = picked;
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
                                  Icon(
                                    Icons.stop,
                                    color: Colors.indigo,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Fin du jeûne',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.indigo.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                formData['end_fasting']?.format(context) ??
                                    'Non défini',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      formData['end_fasting'] != null
                                          ? Colors.indigo.shade900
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
              ),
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
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (value) {
                        setState(() {
                          formData['weight'] =
                              double.tryParse(value) ?? formData['weight'];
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
                        filled: true,
                        fillColor: Colors.white,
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
                        setState() {
                          formData['height'] =
                              double.tryParse(value) ?? formData['height'];
                        }

                        ;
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
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.restaurant_menu,
                      color: Colors.indigo,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Adaptation du menu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cliquez sur le bouton ci-dessous pour adapter votre menu en fonction de vos préférences et métriques.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.indigo.shade600,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _adaptMenu,
                      icon:
                          isLoading
                              ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Icon(
                                Icons.auto_fix_high,
                                color: Colors.white,
                              ),
                      label: Text(
                        isLoading
                            ? 'Adaptation en cours...'
                            : 'Adapter le menu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 3,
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de succès
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.purple.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.indigo,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Plan nutritionnel personnalisé',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Votre plan a été créé avec succès !',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Objectifs nutritionnels
          Text(
            'Vos objectifs quotidiens',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade800,
            ),
          ),
          const SizedBox(height: 15),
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
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNutritionGoal(
                      'Calories',
                      '${nutritionResults['nutrition_plan']['daily_calories']}',
                      'kcal',
                      Colors.blue.shade400,
                      Icons.local_fire_department,
                    ),
                    _buildNutritionGoal(
                      'Protéines',
                      '${nutritionResults['nutrition_plan']['protein_target']}',
                      'g',
                      Colors.purple.shade400,
                      Icons.fitness_center,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNutritionGoal(
                      'Glucides',
                      '${nutritionResults['nutrition_plan']['carbs_target']}',
                      'g',
                      Colors.pink.shade400,
                      Icons.grain,
                    ),
                    _buildNutritionGoal(
                      'Lipides',
                      '${nutritionResults['nutrition_plan']['fats_target']}',
                      'g',
                      Colors.teal.shade400,
                      Icons.opacity,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Plan de repas
          Text(
            'Plan de repas suggéré',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade800,
            ),
          ),
          const SizedBox(height: 15),
          ...((nutritionResults['meal_suggestions']
                      as List<Map<String, String>>?) ??
                  [])
              .map(
                (meal) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.indigo.shade100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.indigo.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.restaurant_menu,
                          color: Colors.indigo,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal['name']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              meal['time']!,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${meal['calories']} kcal',
                          style: TextStyle(
                            color: Colors.indigo.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
          const SizedBox(height: 30),

          // Recommandations
          Text(
            'Recommandations personnalisées',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade800,
            ),
          ),
          const SizedBox(height: 15),
          ...((nutritionResults['recommendations'] as List<String>?) ?? [])
              .map(
                (recommendation) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.indigo.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: Colors.indigo.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          recommendation,
                          style: TextStyle(
                            color: Colors.indigo.shade800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),

          // Résumé des données utilisateur
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.indigo.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Résumé de votre profil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade800,
                  ),
                ),
                const SizedBox(height: 15),
                if ((nutritionResults['user_data']['preferences'] as List)
                    .isNotEmpty) ...[
                  _buildProfileItem(
                    Icons.restaurant,
                    'Préférences',
                    (nutritionResults['user_data']['preferences'] as List).join(
                      ', ',
                    ),
                  ),
                ],
                if (nutritionResults['user_data']['fasting_type'] != null) ...[
                  _buildProfileItem(
                    Icons.schedule,
                    'Type de jeûne',
                    nutritionResults['user_data']['fasting_type'],
                  ),
                ],
                if (nutritionResults['user_data']['start_fasting'] != null &&
                    nutritionResults['user_data']['end_fasting'] != null) ...[
                  _buildProfileItem(
                    Icons.access_time,
                    'Horaires de jeûne',
                    '${nutritionResults['user_data']['start_fasting']} - ${nutritionResults['user_data']['end_fasting']}',
                  ),
                ],
                _buildProfileItem(
                  Icons.monitor_weight,
                  'IMC',
                  '${nutritionResults['user_data']['bmi'].toStringAsFixed(1)} kg/m²',
                ),

                // Nouvelle section pour les recettes
                const SizedBox(height: 20),
                Text(
                  'Recettes détaillées',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade800,
                  ),
                ),
                const SizedBox(height: 15),
                ...recipes
                    .map(
                      (recipe) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.indigo.shade100),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.restaurant_menu,
                                    color: Colors.indigo,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Text(
                                    recipe['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Ingrédients: ${recipe['ingredients'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Étapes de préparation: ${recipe['steps'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Astuces de dégustations: ${recipe['tips'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Préparation: ${recipe['recette'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Temps de préparation: ${recipe['temps_preparation'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Temps de cuisson: ${recipe['temps_cuisson'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Difficulté: ${recipe['difficulte'] ?? 'N/A'}',
                              style: TextStyle(
                                color: Colors.indigo.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _generatePDF,
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: const Text(
                      'Exporter en PDF',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 3,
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

  Widget _buildNutritionGoal(
    String label,
    String value,
    String unit,
    Color color,
    IconData icon,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.4,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            '$value $unit',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo.shade600, size: 18),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.indigo.shade700,
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: Colors.indigo.shade600)),
          ),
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
            ElevatedButton.icon(
              onPressed: _previousStep,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Précédent'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.grey.shade700,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
            )
          else
            const SizedBox.shrink(),
          if (currentStep < totalSteps - 1)
            ElevatedButton.icon(
              onPressed: _nextStep,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Suivant'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 3,
              ),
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
            color: Colors.indigo.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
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
