import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart' as pdf;
import 'package:printing/printing.dart';
import '../widgets/navigation.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class RecettePage extends StatefulWidget {
  final String userId;
  final String? initialCategory;

  const RecettePage({super.key, required this.userId, this.initialCategory});
  @override
  _RecettePageState createState() => _RecettePageState();
}

class _RecettePageState extends State<RecettePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController
  _animationController; // Pour l'animation de génération
  final _textController = TextEditingController();

  final List<Map<String, dynamic>> _selectedRecettes = [];
  bool _isGenerating = false;
  static const _apiKey = "AIzaSyB8Wsuzq9lDNB6VJgKuSEcryqTZ42j7ngo";

  List<Map<String, dynamic>> recettes = [
    {
      'title': 'Ndolé',
      'description':
          'Plat national à base de feuilles de ndolé, arachides et viande/crevettes.',
      'prepTime': '30 min',
      'cookTime': '1h',
      'calories': 600,
      'difficulty': 'Moyen',
      'image': 'assets/ndole.jpeg',
      'category': 'Végétarien',
      'rating': 4.8,
      'ingredients': [
        '500g de feuilles de ndolé',
        '200g d’arachides grillées',
        '500g de viande de bœuf ou crevettes',
        '2 oignons',
        '2 gousses d’ail',
        'Huile',
        'Sel, poivre',
      ],
      'instructions': [
        'Laver et bouillir les feuilles de ndolé pour enlever l’amertume.',
        'Broyer les arachides en pâte.',
        'Faire revenir l’oignon et l’ail dans l’huile.',
        'Ajouter la viande ou crevettes puis la pâte d’arachide.',
        'Incorporer les feuilles de ndolé et laisser mijoter.',
        'Servir chaud avec plantain ou manioc.',
      ],
    },
    {
      'title': 'Poulet DG',
      'description': 'Poulet mijoté avec plantains frits et légumes variés.',
      'prepTime': '25 min',
      'cookTime': '45 min',
      'calories': 700,
      'difficulty': 'Moyen',
      'image': 'assets/poulet DG.jpg',
      'category': 'Viande',
      'rating': 4.7,
      'ingredients': [
        '1 poulet découpé',
        '4 plantains mûrs',
        '2 carottes',
        '2 poivrons',
        '1 oignon',
        'Ail, gingembre',
        'Huile',
        'Sel, poivre',
      ],
      'instructions': [
        'Mariner le poulet avec ail, gingembre et épices.',
        'Frire les morceaux de poulet et réserver.',
        'Frire les plantains coupés en rondelles.',
        'Faire revenir les légumes dans l’huile.',
        'Ajouter le poulet et laisser mijoter.',
        'Incorporer les plantains frits et servir.',
      ],
    },
    {
      'title': 'Eru',
      'description':
          'Plat du Sud-Ouest avec feuilles d’eru, waterleaf, viande et crevettes.',
      'prepTime': '20 min',
      'cookTime': '1h',
      'calories': 500,
      'difficulty': 'Moyen',
      'image': 'assets/eru.jpg',
      'category': 'Végétarien',
      'rating': 4.6,
      'ingredients': [
        '500g de feuilles d’eru',
        '300g de waterleaf',
        '200g de viande fumée',
        '100g de crevettes séchées',
        'Huile de palme',
        'Sel, cube d’assaisonnement',
      ],
      'instructions': [
        'Laver et couper les feuilles.',
        'Cuire la viande fumée et poisson sec.',
        'Ajouter crevettes séchées et assaisonner.',
        'Mettre les feuilles d’eru et waterleaf.',
        'Ajouter huile de palme et laisser mijoter.',
        'Servir avec gari ou waterfufu.',
      ],
    },
    {
      'title': 'Koki',
      'description': 'Gâteau salé à base de haricots blancs et huile de palme.',
      'prepTime': '25 min',
      'cookTime': '1h30',
      'calories': 450,
      'difficulty': 'Moyen',
      'image': 'assets/koki.jpg',
      'category': 'Végétarien',
      'rating': 4.5,
      'ingredients': [
        '500g de haricots blancs',
        'Huile de palme rouge',
        'Feuilles de bananier',
        'Sel',
        'Piments (facultatif)',
      ],
      'instructions': [
        'Éplucher et laver les haricots.',
        'Les broyer en pâte.',
        'Mélanger avec huile de palme et sel.',
        'Verser dans feuilles de bananier.',
        'Cuire à la vapeur 1h30.',
        'Servir avec plantain ou manioc.',
      ],
    },
    {
      'title': 'Achu et sauce jaune',
      'description': 'Plat du Nord-Ouest à base de taro pilé et sauce épicée.',
      'prepTime': '40 min',
      'cookTime': '1h',
      'calories': 650,
      'difficulty': 'Difficile',
      'image': 'assets/achu.jpg',
      'category': 'Végétarien',
      'rating': 4.7,
      'ingredients': [
        '1kg de taro',
        'Huile de palme',
        'Épices jaunes (Achu mix)',
        'Sel gemme',
        'Viande et peau de bœuf',
      ],
      'instructions': [
        'Cuire et piler le taro.',
        'Faire bouillir la viande.',
        'Préparer la sauce avec huile, épices et sel gemme.',
        'Servir avec viande et sauce.',
      ],
    },
    {
      'title': 'Mbongo Tchobi',
      'description': 'Poisson noirci aux épices, spécialité Bassa.',
      'prepTime': '20 min',
      'cookTime': '50 min',
      'calories': 550,
      'difficulty': 'Moyen',
      'image': 'assets/mbongo.jpg',
      'category': 'Poisson',
      'rating': 4.6,
      'ingredients': [
        '1 poisson (bar, capitaine…)',
        'Épices noircies (mbongo, pèbè, njansan, rondelle)',
        'Huile',
        'Tomates',
        'Oignons',
      ],
      'instructions': [
        'Nettoyer et assaisonner le poisson.',
        'Réduire les épices en pâte.',
        'Faire revenir tomates et oignons.',
        'Ajouter la pâte d’épices et le poisson.',
        'Laisser mijoter doucement.',
      ],
    },
    {
      'title': 'Okok',
      'description':
          'Plat du Centre et Sud, feuilles d’okok mélangées à pâte d’arachide.',
      'prepTime': '25 min',
      'cookTime': '1h',
      'calories': 500,
      'difficulty': 'Moyen',
      'image': 'assets/okok.jpg',
      'category': 'Végétarien',
      'rating': 4.4,
      'ingredients': [
        '500g de feuilles d’okok',
        '200g d’arachides',
        'Huile de palme',
        'Sel',
        'Bâton de manioc',
      ],
      'instructions': [
        'Bouillir et égoutter les feuilles.',
        'Préparer pâte d’arachides.',
        'Mélanger feuilles, pâte et huile.',
        'Assaisonner et cuire doucement.',
      ],
    },
    {
      'title': 'Nkui',
      'description':
          'Soupe traditionnelle bamiléké à base d’écorces et racines.',
      'prepTime': '15 min',
      'cookTime': '2h',
      'calories': 300,
      'difficulty': 'Difficile',
      'image': 'assets/nkui.jpg',
      'category': 'Végétarien',
      'rating': 4.3,
      'ingredients': [
        'Écorces et racines de nkui',
        'Eau',
        'Sel',
        'Piment (facultatif)',
      ],
      'instructions': [
        'Faire bouillir les écorces longtemps.',
        'Filtrer pour obtenir une soupe gluante.',
        'Assaisonner au goût.',
        'Servir chaud avec couscous.',
      ],
    },
    {
      'title': 'Suya',
      'description': 'Brochettes épicées populaires au Cameroun et Nigeria.',
      'prepTime': '20 min',
      'cookTime': '20 min',
      'calories': 400,
      'difficulty': 'Facile',
      'image': 'assets/soya.jpg',
      'category': 'Viande',
      'rating': 4.8,
      'ingredients': [
        '500g de viande de bœuf',
        'Poudre d’arachide',
        'Poudre de piment',
        'Oignons',
        'Sel',
      ],
      'instructions': [
        'Découper la viande en lamelles.',
        'Mélanger avec poudre d’arachide, piment et sel.',
        'Mettre sur brochettes et griller.',
        'Servir avec oignons crus.',
      ],
    },
    {
      'title': 'Pepper Soup',
      'description': 'Soupe épicée avec viande ou poisson.',
      'prepTime': '15 min',
      'cookTime': '45 min',
      'calories': 350,
      'difficulty': 'Facile',
      'image': 'assets/peppersoup.jpg',
      'category': 'Viande',
      'rating': 4.5,
      'ingredients': [
        '500g de viande (chèvre, poulet ou poisson)',
        'Épices à pepper soup',
        'Piments frais',
        'Oignons',
        'Sel',
      ],
      'instructions': [
        'Faire bouillir la viande avec épices.',
        'Ajouter oignons et piments écrasés.',
        'Laisser mijoter jusqu’à cuisson.',
        'Servir avec plantain ou igname.',
      ],
    },
    {
      'title': 'Beignets Banane',
      'description':
          'Délicieux dessert camerounais à base de banane mûre et farine.',
      'prepTime': '15 min',
      'cookTime': '20 min',
      'calories': 300,
      'difficulty': 'Facile',
      'image': 'assets/beignetbanane.jpg',
      'category': 'Dessert',
      'rating': 4.6,
      'ingredients': [
        '3 bananes mûres',
        '200g de farine de blé',
        '50g de sucre',
        '1 cuillère à café de levure',
        'Huile de friture',
        'Une pincée de sel',
      ],
      'instructions': [
        'Écraser les bananes dans un bol.',
        'Ajouter la farine, sucre, levure et sel.',
        'Bien mélanger pour obtenir une pâte homogène.',
        'Faire chauffer l’huile dans une poêle.',
        'Déposer des cuillerées de pâte et frire jusqu’à dorure.',
        'Égoutter et servir chaud ou froid.',
      ],
    },
    {
      'title': 'kilichi',
      'description':
          'Brochettes de viande grillée très populaires au Cameroun.',
      'prepTime': '20 min',
      'cookTime': '25 min',
      'calories': 450,
      'difficulty': 'Facile',
      'image': 'assets/kilichi.jpg',
      'category': 'Dessert',
      'rating': 4.7,
      'ingredients': [
        '500g de viande de bœuf',
        '2 cuillères à soupe de poudre d’arachide',
        '1 cuillère à soupe de piment en poudre',
        '1 cuillère à soupe d’huile',
        'Sel',
        'Oignons pour garniture',
      ],
      'instructions': [
        'Découper la viande en petits cubes.',
        'Mélanger avec poudre d’arachide, piment, huile et sel.',
        'Enfiler les morceaux sur des brochettes.',
        'Griller au charbon ou au four jusqu’à cuisson complète.',
        'Servir avec oignons crus et piment en poudre.',
      ],
    },
    // pour l'ajout d'autres recettes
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

    // ✨ AJOUT : Vérifie si une catégorie initiale est passée au widget
    if (widget.initialCategory != null &&
        categories.contains(widget.initialCategory)) {
      selectedCategory = widget.initialCategory!;
    }

    _tabController = TabController(length: 2, vsync: this);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _generateRecetteFromInput() async {
    final userInput = _textController.text;
    if (userInput.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer une idée ou des ingrédients.'),
          backgroundColor: Colors.indigo,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus(); // Cacher le clavier

    setState(() {
      _isGenerating = true;
    });

    try {
      // 1. Initialiser le modèle Gemini
      final model = GenerativeModel(
        model: 'gemini-1.5-flash-latest', // Modèle rapide et efficace
        apiKey: _apiKey,
      );

      // 2. Créer un prompt très précis pour obtenir un JSON
      final prompt = """
        En tant qu'assistant culinaire, crée une recette basée sur la demande de l'utilisateur.
        Demande : "$userInput"

        Ta réponse DOIT ÊTRE un objet JSON valide, sans aucun texte avant ou après (pas de ```json ou autre).
        Le JSON doit contenir EXACTEMENT les clés suivantes :
        - "title": un titre de plat (string).
        - "description": une phrase courte et attractive (string).
        - "prepTime": le temps de préparation, ex: "15 min" (string).
        - "cookTime": le temps de cuisson, ex: "25 min" (string).
        - "calories": une estimation des calories (integer).
        - "difficulty": "Facile", "Moyen", ou "Difficile" (string).
        - "category": "Végétarien", "Poisson", "Viande", ou "Dessert" (string).
        - "rating": une note réaliste entre 3.5 et 5.0 (double).
        - "ingredients": une liste des ingrédients nécessaires (list of strings).
        - "instructions": une liste des étapes de préparation claires (list of strings).

        Interprète la demande pour générer une recette complète et créative.
      """;

      // 3. Envoyer la requête à l'API
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      // 4. Décoder la réponse JSON
      final cleanResponse = response.text!.trim();
      final newRecette = jsonDecode(cleanResponse) as Map<String, dynamic>;

      // 5. Mettre à jour l'interface
      setState(() {
        recettes.insert(0, newRecette); // Ajoute la nouvelle recette au début
        _tabController.animateTo(0); // Bascule vers l'onglet des recettes
        _textController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recette "${newRecette['title']}" créée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Gérer les erreurs (clé API invalide, réponse mal formatée, etc.)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur : Impossible de générer la recette. Veuillez réessayer. Détails : ${e.toString()}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // S'assurer que l'indicateur de chargement disparait
      setState(() {
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50, // ✨ MODIFICATION: Couleur de fond
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✨ MODIFICATION: Header redessiné
            Padding(
              padding: const EdgeInsets.all(20.0),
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
                    'WellBeing',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade900,
                    ),
                  ),
                ],
              ),
            ),
            // ✨ MODIFICATION: Titre de la page redessiné
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vos Recettes',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Découvrez et créez des plats sur-mesure',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // ✨ MODIFICATION: TabBar redessinée
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.indigo,
              labelColor: Colors.indigo,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(text: 'Mes Recettes'),
                Tab(text: 'Générer par IA'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildRecettesTab(), _buildGenerateTab()],
              ),
            ),
          ],
        ),
      ),
      // ✨ MODIFICATION: FAB redessiné
      floatingActionButton:
          _selectedRecettes.isNotEmpty
              ? FloatingActionButton.extended(
                onPressed: _generatePdf,
                backgroundColor: Colors.indigo,
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                label: const Text(
                  "Générer PDF",
                  style: TextStyle(color: Colors.white),
                ),
              )
              : null,
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 3,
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
        // ✨ MODIFICATION: FilterChips redessinés
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(vertical: 15),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 10),
                child: FilterChip(
                  label: Text(categories[index]),
                  selected: selectedCategory == categories[index],
                  onSelected:
                      (selected) =>
                          setState(() => selectedCategory = categories[index]),
                  selectedColor: Colors.indigo.withOpacity(0.1),
                  checkmarkColor: Colors.indigo,
                  labelStyle: TextStyle(
                    color:
                        selectedCategory == categories[index]
                            ? Colors.indigo
                            : Colors.black87,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.indigo.withOpacity(0.2)),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: filteredRecettes.length,
            itemBuilder: (context, index) {
              return _buildRecetteCard(filteredRecettes[index]);
            },
          ),
        ),
      ],
    );
  }

  // ✨ --- L'ONGLET GENERER ENTIÈREMENT REDESSINÉ --- ✨
  Widget _buildGenerateTab() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.5,
          colors: [
            Colors.purple.withOpacity(0.05),
            Colors.indigo.withOpacity(0.0),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Utilisation d'AnimatedSwitcher pour une transition douce
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child:
                    _isGenerating
                        ? _buildGeneratingIndicator()
                        : _buildGeneratorForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pour le formulaire de génération
  Widget _buildGeneratorForm() {
    return Column(
      key: const ValueKey('form'),
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            Icons.auto_awesome,
            size: 40,
            color: Colors.purple.shade300,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Donnez vie à vos idées',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.indigo.shade900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          'Décrivez le plat de vos rêves et laissez notre IA créer une recette unique pour vous.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        TextField(
          controller: _textController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText:
                'Ex: un plat végétarien rapide avec des courgettes et du citron...',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.indigo, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 30),
        // Bouton avec dégradé
        InkWell(
          onTap: _generateRecetteFromInput,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.purple.shade400],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //Icon(Icons.sparkles_outlined, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  'Créer la recette',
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
      ],
    );
  }

  // Widget pour l'animation de chargement futuriste
  Widget _buildGeneratingIndicator() {
    return Column(
      key: const ValueKey('loading'),
      children: [
        const SizedBox(height: 80),
        FadeTransition(
          opacity: _animationController,
          child: Icon(
            Icons.psychology_alt,
            size: 80,
            color: Colors.indigo.shade300,
          ),
        ),
        const SizedBox(height: 30),
        Text(
          'L\'IA concocte votre recette...',
          style: TextStyle(
            fontSize: 18,
            color: Colors.indigo.shade800,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Un instant, la magie opère.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildRecetteCard(Map<String, dynamic> recette) {
    final prepTime = recette['prepTime'] ?? 'N/A';
    final cookTime = recette['cookTime'] ?? 'N/A';
    final calories = recette['calories']?.toString() ?? 'N/A';
    final bool isSelected = _selectedRecettes.contains(recette);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? Border.all(color: Colors.indigo, width: 2) : null,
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
          // --- Image locale ou placeholder ---
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              gradient:
                  recette['image'] == null
                      ? LinearGradient(
                        colors: [
                          Colors.indigo.withOpacity(0.1),
                          Colors.purple.withOpacity(0.1),
                        ],
                      )
                      : null,
              image:
                  recette['image'] != null
                      ? DecorationImage(
                        image: AssetImage(recette['image']),
                        fit: BoxFit.cover,
                      )
                      : null,
            ),
            child:
                recette['image'] == null
                    ? Center(
                      child: Icon(
                        Icons.ramen_dining_sharp,
                        size: 50,
                        color: Colors.indigo.shade200,
                      ),
                    )
                    : null,
          ),
          // --- Infos recette ---
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre + checkbox
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        recette['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade900,
                        ),
                      ),
                    ),
                    Checkbox(
                      value: isSelected,
                      onChanged:
                          (v) => setState(
                            () =>
                                v!
                                    ? _selectedRecettes.add(recette)
                                    : _selectedRecettes.remove(recette),
                          ),
                      activeColor: Colors.indigo,
                    ),
                  ],
                ),
                // Description
                Text(
                  recette['description'],
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 12),
                // Temps + calories
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.purpleAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$prepTime + $cookTime',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 15),
                    Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: Colors.orange.shade300,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$calories kcal',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                // Bouton voir la recette
                ElevatedButton(
                  onPressed: () => _showRecetteDetails(recette),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Voir la recette',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  void _showRecetteDetails(Map<String, dynamic> recette) {
    // Transformer les listes en chaînes de caractères pour l'affichage
    final ingredientsText = (recette['ingredients'] as List<dynamic>)
        .map((item) => '• $item')
        .join('\n');
    final instructionsText = (recette['instructions'] as List<dynamic>)
        .asMap()
        .entries
        .map((entry) => '${entry.key + 1}. ${entry.value}')
        .join('\n\n');
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(recette['title']),
          content: SingleChildScrollView(
            // Pour les recettes longues
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recette['description'],
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Ingrédients :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(ingredientsText),
                SizedBox(height: 15),
                Text(
                  'Instructions :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(instructionsText),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Fermer',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _generatePdf() async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: pdf.PdfPageFormat.a4,
        header: (pw.Context context) {
          return pw.Header(
            level: 0,
            child: pw.Text(
              'Vos Recettes Sélectionnées - WellBeing',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20),
            ),
          );
        },
        build: (pw.Context context) {
          List<pw.Widget> widgets = [];
          for (var recette in _selectedRecettes) {
            widgets.add(
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      recette['title'],
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: pdf.PdfColors.indigo,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Ingrédients:',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children:
                          (recette['ingredients'] as List<dynamic>)
                              .map((i) => pw.Text('• $i'))
                              .toList(),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Instructions:',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children:
                          (recette['instructions'] as List<dynamic>)
                              .asMap()
                              .entries
                              .map((e) => pw.Text('${e.key + 1}. ${e.value}'))
                              .toList(),
                    ),
                    pw.Divider(height: 30, thickness: 1),
                  ],
                ),
              ),
            );
          }
          return widgets;
        },
      ),
    );

    // ✨ --- PARTIE AJOUTÉE POUR LA SAUVEGARDE --- ✨

    // 1. Obtenir le répertoire des documents de l'application
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;

    // 2. Créer un nom de fichier unique basé sur la date et l'heure
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('$path/liste-courses-$timestamp.pdf');

    // 3. Écrire les données du PDF dans le fichier
    await file.writeAsBytes(await doc.save());

    // 4. Afficher une confirmation à l'utilisateur
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Liste de courses sauvegardée dans l\'onglet "Courses" !',
        ),
        backgroundColor: Colors.green,
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
