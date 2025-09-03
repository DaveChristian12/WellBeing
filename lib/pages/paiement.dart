import 'package:flutter/material.dart';

class PagePaiement extends StatefulWidget {
  const PagePaiement({super.key});

  @override
  State<PagePaiement> createState() => _PagePaiementState();
}

class _PagePaiementState extends State<PagePaiement> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _pageActuelle = 0;

  final List<Map<String, dynamic>> _forfaits = [
    {
      'titre': '1 Mois',
      'prix': '1000 FCFA',
      'prixMensuel': '1000 FCFA/mois',
      'economie': '',
      'populaire': false,
      'details': [
        'Accès complet aux recettes',
        'Analyses nutritionnelles',
        'Support technique',
        'Mise à jour régulière',
      ],
    },
    {
      'titre': '3 Mois',
      'prix': '7000 FCFA',
      'prixMensuel': '2333 FCFA/mois',
      'economie': 'Économisez 30%',
      'populaire': true,
      'details': [
        'Tous les avantages de 1 mois',
        'Accès anticipé aux nouvelles fonctionnalités',
        'Rapport nutritionnel mensuel',
        'Support prioritaire',
      ],
    },
    {
      'titre': '1 An',
      'prix': '12000 FCFA',
      'prixMensuel': '1000 FCFA/mois',
      'economie': 'Économisez 65%',
      'populaire': false,
      'details': [
        'Tous les avantages de 3 mois',
        'Consultation nutritionnelle gratuite',
        'Programme personnalisé',
        'Accès à vie aux mises à jour',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _pageActuelle = _pageController.page!.round();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Choisissez votre abonnement",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.indigo),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.indigo),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header avec titre et sous-titre
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text(
                  "Débloquez tout le potentiel",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Accédez à toutes les fonctionnalités premium",
                  style: TextStyle(fontSize: 16, color: Colors.indigo.shade400),
                ),
              ],
            ),
          ),

          // PageView des forfaits
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _forfaits.length,
              itemBuilder: (context, index) {
                final forfait = _forfaits[index];
                return _buildForfaitSlide(
                  titre: forfait['titre'],
                  prix: forfait['prix'],
                  prixMensuel: forfait['prixMensuel'],
                  economie: forfait['economie'],
                  populaire: forfait['populaire'],
                  details: forfait['details'],
                  estActif: _pageActuelle == index,
                );
              },
            ),
          ),

          // Indicateurs de page
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _forfaits.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _pageActuelle == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color:
                        _pageActuelle == index
                            ? Colors.indigo
                            : Colors.indigo.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),

          // Bouton de paiement
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Votre logique de paiement ici
                      bool isPaymentSuccessful = true;

                      if (isPaymentSuccessful) {
                        Navigator.pop(context, true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.payment, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "Souscrire à ${_forfaits[_pageActuelle]['titre']}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Paiement sécurisé • Annulation facile",
                  style: TextStyle(color: Colors.indigo.shade400, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForfaitSlide({
    required String titre,
    required String prix,
    required String prixMensuel,
    required String economie,
    required bool populaire,
    required List<String> details,
    required bool estActif,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: estActif ? 20 : 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: estActif ? Colors.indigo : Colors.indigo.shade100,
          width: estActif ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(estActif ? 0.2 : 0.1),
            blurRadius: estActif ? 20 : 10,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Badge "Populaire"
          if (populaire)
            Positioned(
              top: -1,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo, Colors.indigo.shade700],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "🔥 PLUS POPULAIRE",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                if (populaire) const SizedBox(height: 20),

                // Titre du forfait
                Text(
                  titre,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade700,
                  ),
                ),

                const SizedBox(height: 8),

                // Badge économie
                if (economie.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      economie,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Prix principal
                Text(
                  prix,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.indigo.shade800,
                  ),
                ),

                // Prix mensuel
                Text(
                  prixMensuel,
                  style: TextStyle(fontSize: 14, color: Colors.indigo.shade400),
                ),

                const SizedBox(height: 24),

                // Divider
                Container(height: 1, color: Colors.indigo.shade100),

                const SizedBox(height: 24),

                // Liste des avantages
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: details.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.indigo.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check,
                                color: Colors.indigo,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                details[index],
                                style: TextStyle(
                                  color: Colors.indigo.shade600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
