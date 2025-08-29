import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../pages/accueil.dart';
import '../pages/connexion.dart';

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
  final _poidsController = TextEditingController();
  final _tailleController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedGender;
  bool _isLoading = false;

  // Variables pour les messages d'erreur
  String? _emailError;
  String? _passwordError;
  String? _nameError;
  String? _prenomError;
  String? _poidsError;
  String? _tailleError;
  String? _dateError;
  String? _genderError;

  final List<String> _genders = ['Homme', 'Femme'];

  // Sélectionner la date de naissance
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _performRegister() async {
    // Réinitialiser les messages d'erreur
    setState(() {
      _emailError = null;
      _passwordError = null;
      _nameError = null;
      _prenomError = null;
      _poidsError = null;
      _tailleError = null;
      _dateError = null;
      _genderError = null;
    });

    // Vérifier si les champs sont vides
    bool isValid = true;
    if (_emailController.text.isEmpty) {
      setState(() => _emailError = 'Ce champ est requis');
      isValid = false;
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = 'Ce champ est requis');
      isValid = false;
    }
    if (_nameController.text.isEmpty) {
      setState(() => _nameError = 'Ce champ est requis');
      isValid = false;
    }
    if (_prenomController.text.isEmpty) {
      setState(() => _prenomError = 'Ce champ est requis');
      isValid = false;
    }
    if (_poidsController.text.isEmpty) {
      setState(() => _poidsError = 'Ce champ est requis');
      isValid = false;
    }
    if (_tailleController.text.isEmpty) {
      setState(() => _tailleError = 'Ce champ est requis');
      isValid = false;
    }
    if (_selectedDate == null) {
      setState(() => _dateError = 'Veuillez sélectionner une date');
      isValid = false;
    }
    if (_selectedGender == null) {
      setState(() => _genderError = 'Ce champ est requis');
      isValid = false;
    }

    if (!isValid) return;

    setState(() => _isLoading = true);
    try {
      final result = await _apiService.register(
        email: _emailController.text,
        password: _passwordController.text,
        name: _nameController.text,
        renom: _prenomController.text,
        anneeNaissance: _selectedDate!.year,
        sexe: _selectedGender == "Homme" ? "M" : "F",
        poids: double.parse(_poidsController.text),
        taille: double.parse(_tailleController.text),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Utilisateur créé avec succès !"),
          backgroundColor: Colors.green,
        ),
      );
      // Naviguer vers la page d'accueil après une inscription réussie
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => AccueilPage(userId: result['user_id'].toString()),
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Erreur d\'inscription'),
            content: const Text('Veuillez réessayer à nouveau.'),
            backgroundColor: Colors.white.withOpacity(0.9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          );
        },
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Gérer le bouton de retour
  Future<bool> _onWillPop() async {
    // Naviguer vers la page de connexion
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ConnexionPage()),
    );
    return false; // Empêche le pop par défaut
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/inscription.png'),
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
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        margin: EdgeInsets.all(20),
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
                              if (_emailError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _emailError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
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
                              if (_passwordError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _passwordError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              SizedBox(height: 15),

                              // Champ Nom
                              _buildInputField(
                                controller: _nameController,
                                hintText: 'Nom',
                                icon: Icons.person,
                                iconColor: Colors.green,
                              ),
                              if (_nameError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _nameError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              SizedBox(height: 15),

                              // Champ Prénom/Surnom
                              _buildInputField(
                                controller: _prenomController,
                                hintText: 'Prénom/Surnom',
                                icon: Icons.person,
                                iconColor: Colors.green,
                              ),
                              if (_prenomError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _prenomError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              SizedBox(height: 15),

                              // Champ Date de naissance
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: TextFormField(
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    hintText:
                                        _selectedDate != null
                                            ? "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}"
                                            : 'Date de naissance',
                                    hintStyle: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                    prefixIcon: Icon(
                                      Icons.calendar_today,
                                      color: Colors.green,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 15,
                                    ),
                                  ),
                                  onTap: () => _selectDate(context),
                                ),
                              ),
                              if (_dateError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _dateError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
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
                                    _genderError = null;
                                  });
                                },
                              ),
                              if (_genderError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _genderError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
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
                              if (_poidsError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _poidsError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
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
                              if (_tailleError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 20,
                                  ),
                                  child: Text(
                                    _tailleError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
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
                                      padding: EdgeInsets.symmetric(
                                        vertical: 15,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      elevation: 3,
                                    ),
                                  ),
                              SizedBox(height: 20),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Vous avez déjà un compte ?",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const ConnexionPage(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      "Se connecter",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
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
