import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:wellbeing/pages/accueil.dart';
import '../widgets/navigation.dart';
import '../pages/nutrition.dart';
import '../pages/paiement.dart';
import '../services/gemini_service.dart';
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import '../pages/accueil.dart';

class MenuPage extends StatefulWidget {
  final String userId;

  const MenuPage({super.key, required this.userId});

  @override
  _MenuPageState createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> with TickerProviderStateMixin {
  final GeminiService _geminiService = GeminiService();
  static const apiKey = "AIzaSyB8Wsuzq9lDNB6VJgKuSEcryqTZ42j7ngo";

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = false;
  List<Map<String, dynamic>> menus = [
    {
      'title': 'Menu Équilibré Premium',
      'description': 'Menu généré par l\'IA selon vos besoins nutritionnels',
      'calories': '1800 kcal',
      'type': 'Recommandé',
      'icon': Icons.psychology,
      'color': Colors.indigo,
      'gradient': [Colors.indigo.shade400, Colors.indigo.shade600],
      'meals': [
        {
          'type': 'Petit-déjeuner',
          'name': 'Smoothie bowl aux fruits rouges',
          'calories': '350 kcal',
          'ingredients': ['Banane', 'Fruits rouges', 'Avoine', 'Amandes'],
        },
        {
          'type': 'Déjeuner',
          'name': 'Salade de quinoa au saumon',
          'calories': '650 kcal',
          'ingredients': ['Quinoa', 'Saumon', 'Avocat', 'Légumes verts'],
        },
        {
          'type': 'Dîner',
          'name': 'Poulet grillé aux légumes',
          'calories': '550 kcal',
          'ingredients': [
            'Poulet',
            'Brocolis',
            'Patate douce',
            'Huile d\'olive',
          ],
        },
        {
          'type': 'Collation',
          'name': 'Yaourt grec aux noix',
          'calories': '250 kcal',
          'ingredients': ['Yaourt grec', 'Noix', 'Miel', 'Graines de chia'],
        },
      ],
    },
    {
      'title': 'Menu Protéiné Intense',
      'description': 'Riche en protéines pour la musculation et le sport',
      'calories': '2200 kcal',
      'type': 'Sport',
      'icon': Icons.fitness_center,
      'color': Colors.purple,
      'gradient': [Colors.purple.shade400, Colors.purple.shade600],
      'meals': [
        {
          'type': 'Petit-déjeuner',
          'name': 'Omelette protéinée',
          'calories': '450 kcal',
          'ingredients': ['3 œufs', 'Blanc d\'œuf', 'Épinards', 'Fromage'],
        },
        {
          'type': 'Déjeuner',
          'name': 'Bowl de bœuf et riz',
          'calories': '750 kcal',
          'ingredients': [
            'Bœuf maigre',
            'Riz basmati',
            'Légumes',
            'Sauce soja',
          ],
        },
        {
          'type': 'Dîner',
          'name': 'Saumon aux lentilles',
          'calories': '700 kcal',
          'ingredients': ['Saumon', 'Lentilles', 'Épinards', 'Huile de coco'],
        },
        {
          'type': 'Collation',
          'name': 'Shake protéiné',
          'calories': '300 kcal',
          'ingredients': [
            'Protéine whey',
            'Banane',
            'Beurre d\'amande',
            'Lait',
          ],
        },
      ],
    },
    {
      'title': 'Menu Végétarien Zen',
      'description': 'Options végétales équilibrées et savoureuses',
      'calories': '1600 kcal',
      'type': 'Végétarien',
      'icon': Icons.eco,
      'color': Colors.teal,
      'gradient': [Colors.teal.shade400, Colors.teal.shade600],
      'meals': [
        {
          'type': 'Petit-déjeuner',
          'name': 'Porridge aux graines',
          'calories': '320 kcal',
          'ingredients': ['Avoine', 'Lait d\'amande', 'Graines', 'Fruits'],
        },
        {
          'type': 'Déjeuner',
          'name': 'Buddha bowl végétarien',
          'calories': '600 kcal',
          'ingredients': ['Quinoa', 'Pois chiches', 'Avocat', 'Légumes'],
        },
        {
          'type': 'Dîner',
          'name': 'Curry de lentilles',
          'calories': '500 kcal',
          'ingredients': ['Lentilles', 'Lait de coco', 'Épices', 'Légumes'],
        },
        {
          'type': 'Collation',
          'name': 'Energy balls',
          'calories': '180 kcal',
          'ingredients': ['Dattes', 'Amandes', 'Cacao', 'Noix de coco'],
        },
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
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

  Future<String> generateMenuWithAI(Map<String, dynamic> preferences) async {
    final model = GenerativeModel(
      model: 'gemini-1.5-flash-latest',
      apiKey: apiKey,
    );

    String prompt = '''
    Génère un menu personnalisé en JSON avec les préférences suivantes:
    - Pays/Région: ${preferences['country']} (IMPORTANT: utilise principalement des plats traditionnels et ingrédients locaux de ce pays)
    - Type de régime: ${preferences['diet']}
    - Objectif: ${preferences['goal']}
    - Allergies: ${preferences['allergies']}
    - Préférences: ${preferences['preferences']}
    - Nombre de calories par jour: ${preferences['calories']}

    INSTRUCTIONS SPÉCIALES POUR LA CUISINE LOCALE:
    - Si le pays est ${preferences['country']}, privilégie les plats traditionnels et ingrédients typiques de ce pays
    - Adapte les portions et épices selon les habitudes culinaires locales
    - Inclus des alternatives locales aux ingrédients non disponibles
    - Respecte les traditions alimentaires et horaires de repas du pays
    
    Exemples d'adaptations par région:
    - Cameroun: Ndolé, Poulet DG, Plantain, Igname, Macabo, Poisson braisé, etc.
    - France: Ratatouille, Coq au vin, Salade niçoise, Quiche, etc.
    - Sénégal: Thieboudienne, Yassa, Mafé, Bissap, etc.
    - Maroc: Tajines, Couscous, Pastilla, Harira, etc.

    Le JSON doit avoir cette structure exacte:
    {
      "title": "Menu ${preferences['country']} - [Nom personnalisé]",
      "description": "Menu inspiré de la cuisine ${preferences['country']} adapté à vos besoins",
      "calories": "Total kcal/jour",
      "type": "Cuisine ${preferences['country']}",
      "meals": [
        {
          "type": "Petit-déjeuner",
          "name": "Nom du plat local",
          "calories": "XXX kcal",
          "ingredients": ["ingrédients locaux disponibles dans ${preferences['country']}"]
        },
        {
          "type": "Déjeuner",
          "name": "Plat principal traditionnel de ${preferences['country']}", 
          "calories": "XXX kcal",
          "ingredients": ["ingrédients typiques de ${preferences['country']}"]
        },
        {
          "type": "Dîner",
          "name": "Plat du soir adapté aux habitudes de ${preferences['country']}",
          "calories": "XXX kcal", 
          "ingredients": ["ingrédients locaux"]
        },
        {
          "type": "Collation",
          "name": "Snack traditionnel ou fruit local",
          "calories": "XXX kcal",
          "ingredients": ["produits locaux"]
        }
      ]
    }

    Réponds uniquement avec le JSON, sans texte supplémentaire.
    ''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? '';
  }

  Future<void> _generatePDF(Map<String, dynamic> menu) async {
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
                menu['title'],
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Description: ${menu['description']}',
              style: pw.TextStyle(fontSize: 16),
            ),
            pw.Text(
              'Calories totales: ${menu['calories']}',
              style: pw.TextStyle(fontSize: 16),
            ),
            pw.Text('Type: ${menu['type']}', style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),
            pw.Text(
              'Repas inclus:',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            ...menu['meals'].map<pw.Widget>((meal) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${meal['type']}: ${meal['name']}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text('Calories: ${meal['calories']}'),
                  pw.Text('Ingrédients: ${meal['ingredients'].join(', ')}'),
                  pw.SizedBox(height: 15),
                ],
              );
            }).toList(),
          ];
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}/menu_${menu['title'].replaceAll(' ', '_')}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    await OpenFile.open(file.path);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PDF téléchargé avec succès : ${file.path}'),
        backgroundColor: Colors.indigo,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) {
          return;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AccueilPage(userId: widget.userId),
          ),
        );
      },
      child: Scaffold(
        backgroundColor: Colors.indigo.shade50,
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 120.0,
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

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Menus Intelligents',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo.shade900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Nutrition personnalisée par IA ✨',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.purple.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildGenerateButton(),
                      const SizedBox(height: 30),
                      _buildSectionTitle(),
                      const SizedBox(height: 20),
                      // Scroll horizontal des menus
                      Container(
                        height: 700, // Hauteur fixe pour le scroll horizontal
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: menus.length,
                          itemBuilder: (context, index) {
                            return Container(
                              width: 320, // Largeur fixe pour chaque carte
                              margin: const EdgeInsets.only(right: 16),
                              child: _buildEnhancedMenuCard(menus[index]),
                            );
                          },
                        ),
                      ),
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
          currentIndex: 1,
        ),
      ),
    );
  }

  Widget _buildModernHeader() {
    return Row(
      children: [
        Image.asset(
          'assets/logo.png',
          width: 32,
          height: 32,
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

  Widget _buildGenerateButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade400, Colors.purple.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(25),
            onTap: () async {
              // <-- 1. Rendre la fonction asynchrone avec "async"
              // 2. Attendre le résultat (true/false) de la page de paiement
              final paymentSuccess = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (context) => const PagePaiement()),
              );

              // 3. Vérifier si le paiement a réussi avant de continuer
              // L'ajout de "mounted" est une bonne pratique pour éviter les erreurs
              if (paymentSuccess == true && mounted) {
                // Si le paiement est OK, on lance la boîte de dialogue
                _showGenerateMenuDialog();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Créer un menu personnalisé',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        'Menus Recommandés',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.indigo.shade900,
        ),
      ),
    );
  }

  Widget _buildEnhancedMenuCard(Map<String, dynamic> menu) {
    return Container(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header de la carte
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: menu['gradient'],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          menu['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              menu['title'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              menu['description'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          menu['type'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        menu['calories'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Contenu de la carte
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.restaurant, color: menu['color'], size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Repas inclus',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...menu['meals']
                      .take(4)
                      .map<Widget>(
                        (meal) => _buildMealPreview(meal, menu['color']),
                      )
                      .toList(),
                  if (menu['meals'].length > 2)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '+ ${menu['meals'].length - 2} autres repas',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showMenuDetails(menu),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: menu['color']),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Voir détails',
                            style: TextStyle(
                              color: menu['color'],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _generatePDF(menu),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: menu['color'],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Télécharger',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealPreview(Map<String, dynamic> meal, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              meal['type'],
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              meal['name'],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            meal['calories'],
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateMenuDialog() {
    final dietController = TextEditingController();
    final goalController = TextEditingController();
    final allergiesController = TextEditingController();
    final preferencesController = TextEditingController();
    final caloriesController = TextEditingController();

    String selectedDiet = 'Équilibré';
    String selectedGoal = 'Perte de poids';
    String selectedCountry = 'France';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.indigo, Colors.purple],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Flexible(
                    child: Text(
                      'Menu Personnalisé IA',
                      style: TextStyle(fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: Container(
                width: double.maxFinite,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedCountry,
                        decoration: InputDecoration(
                          labelText: 'Pays/Région',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.public,
                            color: Colors.indigo.shade600,
                          ),
                          filled: true,
                          fillColor: Colors.indigo.shade50,
                        ),
                        items:
                            [
                                  'France',
                                  'Cameroun',
                                  'Sénégal',
                                  'Côte d\'Ivoire',
                                  'Mali',
                                  'Burkina Faso',
                                  'Niger',
                                  'Guinée',
                                  'Bénin',
                                  'Togo',
                                  'Madagascar',
                                  'Maurice',
                                  'Réunion',
                                  'Gabon',
                                  'Congo',
                                  'RDC',
                                  'Tchad',
                                  'Centrafrique',
                                  'Maroc',
                                  'Tunisie',
                                  'Algérie',
                                  'Canada',
                                  'Belgique',
                                  'Suisse',
                                  'Liban',
                                  'Haïti',
                                  'Autre',
                                ]
                                .map(
                                  (country) => DropdownMenuItem(
                                    value: country,
                                    child: Row(
                                      children: [
                                        Text(_getCountryFlag(country)),
                                        const SizedBox(width: 8),
                                        Text(country),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (value) =>
                                setDialogState(() => selectedCountry = value!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedDiet,
                        decoration: InputDecoration(
                          labelText: 'Type de régime',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.restaurant_menu,
                            color: Colors.purple.shade600,
                          ),
                        ),
                        items:
                            [
                                  'Équilibré',
                                  'Végétarien',
                                  'Vegan',
                                  'Protéiné',
                                  'Cétogène',
                                  'Méditerranéen',
                                  'Halal',
                                  'Sans Gluten',
                                ]
                                .map(
                                  (diet) => DropdownMenuItem(
                                    value: diet,
                                    child: Text(diet),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (value) =>
                                setDialogState(() => selectedDiet = value!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedGoal,
                        decoration: InputDecoration(
                          labelText: 'Objectif',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.flag,
                            color: Colors.indigo.shade600,
                          ),
                        ),
                        items:
                            [
                                  'Perte de poids',
                                  'Maintien de poids',
                                  'Prise de masse',
                                  'Définition musculaire',
                                  'Améliorer la santé',
                                ]
                                .map(
                                  (goal) => DropdownMenuItem(
                                    value: goal,
                                    child: Text(goal),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (value) =>
                                setDialogState(() => selectedGoal = value!),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: caloriesController,
                        decoration: InputDecoration(
                          labelText: 'Calories par jour',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.local_fire_department,
                            color: Colors.purple.shade600,
                          ),
                          hintText: 'ex: 2000',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: allergiesController,
                        decoration: InputDecoration(
                          labelText: 'Allergies/Intolérances',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.warning,
                            color: Colors.indigo.shade600,
                          ),
                          hintText: 'ex: Noix, Gluten, Lactose...',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: preferencesController,
                        decoration: InputDecoration(
                          labelText: 'Préférences alimentaires',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          prefixIcon: Icon(
                            Icons.favorite,
                            color: Colors.purple.shade600,
                          ),
                          hintText: 'ex: J\'aime les épices, pas de poisson...',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.indigo.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.indigo.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'L\'IA adaptera les suggestions selon la cuisine locale de $selectedCountry 🌍',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.indigo.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Annuler',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo, Colors.purple],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _generateCustomMenu({
                        'country': selectedCountry,
                        'diet': selectedDiet,
                        'goal': selectedGoal,
                        'calories':
                            caloriesController.text.isNotEmpty
                                ? caloriesController.text
                                : 'Auto',
                        'allergies':
                            allergiesController.text.isNotEmpty
                                ? allergiesController.text
                                : 'Aucune',
                        'preferences':
                            preferencesController.text.isNotEmpty
                                ? preferencesController.text
                                : 'Aucune préférence particulière',
                      });
                    },
                    child: const Text(
                      'Générer avec IA ✨',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getCountryFlag(String country) {
    Map<String, String> flags = {
      'France': '🇫🇷',
      'Cameroun': '🇨🇲',
      'Sénégal': '🇸🇳',
      'Côte d\'Ivoire': '🇨🇮',
      'Mali': '🇲🇱',
      'Burkina Faso': '🇧🇫',
      'Niger': '🇳🇪',
      'Guinée': '🇬🇳',
      'Bénin': '🇧🇯',
      'Togo': '🇹🇬',
      'Madagascar': '🇲🇬',
      'Maurice': '🇲🇺',
      'Réunion': '🇷🇪',
      'Gabon': '🇬🇦',
      'Congo': '🇨🇬',
      'RDC': '🇨🇩',
      'Tchad': '🇹🇩',
      'Centrafrique': '🇨🇫',
      'Maroc': '🇲🇦',
      'Tunisie': '🇹🇳',
      'Algérie': '🇩🇿',
      'Canada': '🇨🇦',
      'Belgique': '🇧🇪',
      'Suisse': '🇨🇭',
      'Liban': '🇱🇧',
      'Haïti': '🇭🇹',
      'Autre': '🌍',
    };
    return flags[country] ?? '🌍';
  }

  void _generateCustomMenu(Map<String, dynamic> preferences) async {
    setState(() => _isLoading = true);

    _showLoadingDialog();

    try {
      String aiResponse = await generateMenuWithAI(preferences);
      Navigator.of(context, rootNavigator: true).pop();

      try {
        String cleanJson = aiResponse.trim();
        if (cleanJson.startsWith('```json')) {
          cleanJson = cleanJson.substring(7);
        }
        if (cleanJson.endsWith('```')) {
          cleanJson = cleanJson.substring(0, cleanJson.length - 3);
        }

        final menuData = json.decode(cleanJson);

        final newMenu = {
          'title': menuData['title'] ?? 'Menu IA Personnalisé',
          'description':
              menuData['description'] ?? 'Menu généré selon vos préférences',
          'calories': menuData['calories'] ?? 'Non spécifié',
          'type': 'IA Custom',
          'icon': Icons.auto_awesome,
          'color': Colors.indigo,
          'gradient': [Colors.indigo.shade400, Colors.purple.shade400],
          'meals': menuData['meals'] ?? [],
        };

        setState(() {
          menus.insert(0, newMenu);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✨ Menu personnalisé créé avec succès !'),
            backgroundColor: Colors.indigo,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        throw Exception('Erreur de parsing JSON: $e');
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur lors de la génération: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [Colors.indigo.shade50, Colors.purple.shade50],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo, Colors.purple],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'IA en action...',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Création de votre menu personnalisé',
                  style: TextStyle(fontSize: 14, color: Colors.purple.shade600),
                ),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMenuDetails(Map<String, dynamic> menu) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: menu['gradient'],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          menu['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              menu['title'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              menu['calories'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          menu['description'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Programme nutritionnel détaillé',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo.shade900,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ...menu['meals'].map<Widget>((meal) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: menu['color'].withOpacity(0.05),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: menu['color'].withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: menu['color'],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        meal['type'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        meal['calories'],
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  meal['name'],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Ingrédients:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children:
                                      meal['ingredients'].map<Widget>((
                                        ingredient,
                                      ) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                          child: Text(
                                            ingredient,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: menu['color']),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Fermer',
                            style: TextStyle(
                              color: menu['color'],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _generatePDF(menu);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: menu['color'],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Télécharger',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }
}
