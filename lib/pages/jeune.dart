import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/navigation.dart';
import '../pages/accueil.dart';

class JeunePage extends StatefulWidget {
  final String userId;

  const JeunePage({super.key, required this.userId});

  @override
  State<JeunePage> createState() => _JeunePageState();
}

class _JeunePageState extends State<JeunePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Variables pour le jeûne
  int _fastingDays = 1;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isActiveFasting = false;
  String _fastingType = 'Intermittent 16:8';

  // Timer pour le suivi en temps réel
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;

  // Liste des types de jeûne
  final List<Map<String, dynamic>> _fastingTypes = [
    {
      'name': 'Intermittent 16:8',
      'description': '16h de jeûne, 8h d\'alimentation',
      'icon': Icons.schedule,
      'color': Colors.blue,
      'benefits': ['Perte de poids', 'Amélioration métabolique', 'Simplicité'],
    },
    {
      'name': 'Intermittent 18:6',
      'description': '18h de jeûne, 6h d\'alimentation',
      'icon': Icons.timer,
      'color': Colors.purple,
      'benefits': [
        'Autophagie renforcée',
        'Perte de poids rapide',
        'Discipline',
      ],
    },
    {
      'name': 'OMAD (One Meal a Day)',
      'description': 'Un seul repas par jour',
      'icon': Icons.restaurant,
      'color': Colors.orange,
      'benefits': [
        'Économie de temps',
        'Perte de poids importante',
        'Simplicité',
      ],
    },
    {
      'name': 'Jeûne de 24h',
      'description': 'Jeûne complet pendant 24 heures',
      'icon': Icons.today,
      'color': Colors.green,
      'benefits': [
        'Détox profonde',
        'Régénération cellulaire',
        'Discipline mentale',
      ],
    },
    {
      'name': 'Jeûne prolongé',
      'description': 'Jeûne de plusieurs jours',
      'icon': Icons.calendar_month,
      'color': Colors.red,
      'benefits': [
        'Régénération maximale',
        'Autophagie complète',
        'Reset métabolique',
      ],
    },
  ];

  // Conseils nutritionnels par jour
  final Map<int, Map<String, dynamic>> _dailyAdvice = {
    1: {
      'title': 'Premier jour - Adaptation',
      'advice': 'Hydratez-vous bien et écoutez votre corps',
      'tips': [
        'Buvez au moins 2L d\'eau',
        'Évitez les activités intenses',
        'Mangez léger la veille',
        'Préparez-vous mentalement',
      ],
      'warning': 'Il est normal de ressentir une légère faim',
    },
    2: {
      'title': 'Deuxième jour - Stabilisation',
      'advice': 'Votre corps commence à s\'adapter au jeûne',
      'tips': [
        'Maintenez une hydratation constante',
        'Occupez votre esprit',
        'Évitez les tentations alimentaires',
        'Reposez-vous suffisamment',
      ],
      'warning': 'Surveillez les signes de fatigue excessive',
    },
    3: {
      'title': 'Troisième jour - Cétose',
      'advice': 'Votre corps entre en cétose nutritionnelle',
      'tips': [
        'L\'énergie devrait revenir',
        'Continuez l\'hydratation',
        'Surveillez votre haleine (acétone)',
        'Restez actif mais modérément',
      ],
      'warning': 'Consultez si vous ressentez des malaises',
    },
  };

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startFasting() {
    setState(() {
      _startDate = DateTime.now();
      _endDate = _startDate!.add(Duration(days: _fastingDays));
      _isActiveFasting = true;
      _elapsedTime = Duration.zero;
    });

    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_isActiveFasting) {
        setState(() {
          _elapsedTime = DateTime.now().difference(_startDate!);
        });

        // Arrêter automatiquement si la durée est atteinte
        if (_elapsedTime.inDays >= _fastingDays) {
          _stopFasting();
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Jeûne de $_fastingDays jour(s) commencé !'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _stopFasting() {
    setState(() {
      _isActiveFasting = false;
    });
    _timer?.cancel();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jeûne terminé ! Félicitations !'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  double get _progressPercentage {
    if (!_isActiveFasting || _startDate == null) return 0.0;

    final totalMinutes = _fastingDays * 24 * 60;
    final elapsedMinutes = _elapsedTime.inMinutes;

    return (elapsedMinutes / totalMinutes).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildHeader(),
                      _buildCurrentStatus(),
                      _buildFastingTypeSelector(),
                      _buildDurationSelector(),
                      _buildActionButtons(),
                      _buildDailyAdvice(),
                      _buildNutritionalTips(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 0,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF1A237E),
            Color(0xFF3F51B5),
          ], // Indigo foncé vers indigo
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccueilPage(userId: widget.userId),
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              const Text(
                'WellBeing',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(
                Icons.favorite,
                color: Colors.white.withOpacity(0.9),
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                'Suivi de Jeûne',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Votre guide personnel pour un jeûne sain et contrôlé',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatus() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'État actuel',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isActiveFasting ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isActiveFasting ? 'En cours' : 'Inactif',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (_isActiveFasting) ...[
            // Cercle de progression
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: _progressPercentage,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${(_progressPercentage * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade900,
                      ),
                    ),
                    Text(
                      'Accompli',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Informations détaillées
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatusInfo(
                  'Temps écoulé',
                  '${_elapsedTime.inHours}h ${_elapsedTime.inMinutes % 60}m',
                  Icons.timer,
                  Colors.blue,
                ),
                _buildStatusInfo(
                  'Temps restant',
                  '${(_fastingDays * 24 - _elapsedTime.inHours)}h',
                  Icons.schedule,
                  Colors.orange,
                ),
              ],
            ),
          ] else ...[
            // État inactif
            Column(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 80,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucun jeûne en cours',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Configurez votre jeûne ci-dessous pour commencer',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusInfo(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.indigo.shade900,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildFastingTypeSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Type de jeûne',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _fastingTypes.length,
              itemBuilder: (context, index) {
                final type = _fastingTypes[index];
                final isSelected = _fastingType == type['name'];

                return GestureDetector(
                  onTap: () {
                    if (!_isActiveFasting) {
                      setState(() {
                        _fastingType = type['name'];
                      });
                    }
                  },
                  child: Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 15),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? type['color'].withOpacity(0.1)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color:
                            isSelected ? type['color'] : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: type['color'].withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(type['icon'], color: type['color'], size: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                type['name'],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo.shade900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          type['description'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSelector() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Durée du jeûne',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade900,
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_fastingDays jour${_fastingDays > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade700,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed:
                        _isActiveFasting
                            ? null
                            : () {
                              if (_fastingDays > 1) {
                                setState(() {
                                  _fastingDays--;
                                });
                              }
                            },
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Colors.indigo,
                  ),
                  IconButton(
                    onPressed:
                        _isActiveFasting
                            ? null
                            : () {
                              if (_fastingDays < 7) {
                                setState(() {
                                  _fastingDays++;
                                });
                              }
                            },
                    icon: const Icon(Icons.add_circle_outline),
                    color: Colors.indigo,
                  ),
                ],
              ),
            ],
          ),

          Slider(
            value: _fastingDays.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            activeColor: Colors.indigo,
            onChanged:
                _isActiveFasting
                    ? null
                    : (value) {
                      setState(() {
                        _fastingDays = value.round();
                      });
                    },
          ),

          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1 jour', style: TextStyle(color: Colors.grey[600])),
              Text('7 jours', style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isActiveFasting ? _stopFasting : _startFasting,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isActiveFasting ? Colors.red : Colors.indigo,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isActiveFasting ? Icons.stop : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isActiveFasting
                        ? 'Arrêter le jeûne'
                        : 'Commencer le jeûne',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAdvice() {
    if (!_isActiveFasting) return const SizedBox.shrink();

    final currentDay = _elapsedTime.inDays + 1;
    final advice = _dailyAdvice[currentDay.clamp(1, 3)];

    if (advice == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              Text(
                advice['title'],
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            advice['advice'],
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          const SizedBox(height: 15),

          Text(
            'Conseils du jour :',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade700,
            ),
          ),
          const SizedBox(height: 8),

          ...advice['tips']
              .map<Widget>(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tip,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),

          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_outlined, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    advice['warning'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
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

  Widget _buildNutritionalTips() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.restaurant_menu, color: Colors.green, size: 24),
              const SizedBox(width: 8),
              Text(
                'Conseils nutritionnels',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          _buildNutritionalTip(
            'Hydratation',
            'Buvez au moins 2-3L d\'eau par jour',
            Icons.water_drop,
            Colors.blue,
          ),
          _buildNutritionalTip(
            'Électrolytes',
            'Ajoutez un peu de sel dans votre eau',
            Icons.grain,
            Colors.orange,
          ),
          _buildNutritionalTip(
            'Repos',
            'Dormez 7-8h pour optimiser les bénéfices',
            Icons.bedtime,
            Colors.purple,
          ),
          _buildNutritionalTip(
            'Activité',
            'Privilégiez les exercices légers',
            Icons.directions_walk,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionalTip(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade900,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
