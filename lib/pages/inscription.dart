import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../pages/connexion.dart'; // Pour naviguer vers la page de connexion

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<InscriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  // Contrôleurs
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _prenomController = TextEditingController();
  final _poidsController = TextEditingController(text: "65");
  final _tailleController = TextEditingController(text: "170");

  String? _selectedYear;
  String? _selectedGender;
  bool _isLoading = false;

  final List<String> _years = List.generate(
    80,
    (index) => (2024 - index).toString(),
  );
  final List<String> _genders = ['Homme', 'Femme'];

  Future<void> _performRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final result = await _apiService.register(
          email: _emailController.text,
          password: _passwordController.text,
          name: _nameController.text,
          prenom: _prenomController.text,
          anneeNaissance: int.parse(_selectedYear ?? "2000"),
          sexe:
              _selectedGender == "Homme"
                  ? "M"
                  : (_selectedGender == "Femme" ? "F" : "A"),
          poids: double.parse(_poidsController.text),
          taille: double.parse(_tailleController.text),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Utilisateur créé avec succès ! ID: ${result['user_id']}",
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Naviguer vers la page de connexion après une inscription réussie
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ConnexionPage()),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/inscription.png',
            ), // Remplacez par votre image de fond
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.6),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header avec logo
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

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Container(
                      padding: EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.50),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Titre
                            Text(
                              'Créer un compte',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 30),

                            // Champ Email
                            _buildInputField(
                              controller: _emailController,
                              hintText: 'Email',
                              icon: Icons.email,
                              iconColor: Colors.green,
                            ),
                            SizedBox(height: 15),

                            // Champ Mot de passe
                            _buildInputField(
                              controller: _passwordController,
                              hintText: 'Mot de passe',
                              icon: Icons.lock,
                              iconColor: Colors.green,
                              isPassword: true,
                            ),
                            SizedBox(height: 15),

                            // Champ Nom
                            _buildInputField(
                              controller: _nameController,
                              hintText: 'Nom',
                              icon: Icons.person,
                              iconColor: Colors.green,
                            ),
                            SizedBox(height: 15),

                            // Champ Prénom/Surnom
                            _buildInputField(
                              controller: _prenomController,
                              hintText: 'Prénom/Surnom',
                              icon: Icons.person,
                              iconColor: Colors.green,
                            ),
                            SizedBox(height: 15),

                            // Dropdown Année de naissance
                            _buildDropdownField(
                              value: _selectedYear,
                              hintText: 'Année naissance',
                              icon: Icons.calendar_today,
                              iconColor: Colors.green,
                              items: _years,
                              onChanged: (value) {
                                setState(() {
                                  _selectedYear = value;
                                });
                              },
                            ),
                            SizedBox(height: 15),

                            // Dropdown Sexe
                            _buildDropdownField(
                              value: _selectedGender,
                              hintText: 'Sexe',
                              icon: Icons.wc,
                              iconColor: Colors.green,
                              items: _genders,
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                });
                              },
                            ),
                            SizedBox(height: 15),

                            // Champ Poids
                            _buildInputField(
                              controller: _poidsController,
                              hintText: 'Poids (Kg)',
                              icon: Icons.monitor_weight,
                              iconColor: Colors.green,
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 15),

                            // Champ Taille
                            _buildInputField(
                              controller: _tailleController,
                              hintText: 'Taille (cm)',
                              icon: Icons.height,
                              iconColor: Colors.green,
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 30),

                            // Bouton S'inscrire
                            _isLoading
                                ? Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.green,
                                  ),
                                )
                                : ElevatedButton(
                                  onPressed: _performRegister,
                                  child: Text(
                                    "S'inscrire",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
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
                            SizedBox(height: 20),

                            // Bouton de navigation vers la connexion
                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ConnexionPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Déjà un compte ? Se connecter",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required Color iconColor,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: iconColor),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ce champ est requis';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String hintText,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: Icon(icon, color: iconColor),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
        items:
            items.map<DropdownMenuItem<String>>((String item) {
              return DropdownMenuItem<String>(value: item, child: Text(item));
            }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ce champ est requis';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _prenomController.dispose();
    _poidsController.dispose();
    _tailleController.dispose();
    super.dispose();
  }
}
