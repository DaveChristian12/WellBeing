import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import '../widgets/navigation.dart';
import '../pages/accueil.dart';

class CoursesPage extends StatefulWidget {
  final String userId;

  const CoursesPage({super.key, required this.userId});

  @override
  _CoursesPageState createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<File> _pdfFiles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdfFiles();
  }

  // Charge les fichiers PDF depuis le répertoire de l'application
  Future<void> _loadPdfFiles() async {
    setState(() {
      _isLoading = true;
    });

    final directory = await getApplicationDocumentsDirectory();
    final List<FileSystemEntity> entities = directory.listSync();
    final List<File> files =
        entities
            .whereType<File>()
            .where((file) => file.path.endsWith('.pdf'))
            .toList();

    // Trier les fichiers du plus récent au plus ancien
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

    setState(() {
      _pdfFiles = files;
      _isLoading = false;
    });
  }

  // Ouvre un fichier PDF
  Future<void> _openPdf(File file) async {
    await OpenFile.open(file.path);
  }

  // Supprime un fichier PDF et rafraîchit la liste
  Future<void> _deletePdf(File file) async {
    bool confirmed =
        await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Confirmer la suppression'),
                content: const Text(
                  'Voulez-vous vraiment supprimer cette liste de courses ?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Annuler'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      'Supprimer',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
        ) ??
        false;

    if (confirmed) {
      await file.delete();
      await _loadPdfFiles(); // Rafraîchir la liste
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mes Listes de Courses',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ), // Icône de flèche retour
          onPressed: () {
            // Action de redirection vers la page d'accueil
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AccueilPage(userId: widget.userId),
              ),
            );
          },
        ),
        automaticallyImplyLeading: false,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _pdfFiles.isEmpty
              ? _buildEmptyState()
              : _buildFilesList(),
      bottomNavigationBar: BottomNavigationWidget(
        userId: widget.userId,
        currentIndex: 0,
      ),
    );
  }

  Widget _buildFilesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _pdfFiles.length,
      itemBuilder: (context, index) {
        final file = _pdfFiles[index];
        final fileName = path.basename(file.path);
        final modifDate = file.lastModifiedSync();
        final formattedDate = DateFormat(
          'dd/MM/yyyy à HH:mm',
        ).format(modifDate);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.indigo),
            title: Text(
              'Liste du $formattedDate',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(fileName),
            onTap: () => _openPdf(file),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deletePdf(file),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text(
            'Aucune liste de courses',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Générez un PDF depuis vos recettes\npour qu\'il apparaisse ici.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
