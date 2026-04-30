import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/note.dart';
import '../services/note_service.dart';
import '../services/connectivity_service.dart';
import '../pages/create_page.dart';
import '../pages/api_notes_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ConnectivityService _connectivityService = ConnectivityService();
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _listenToConnectivity();
  }

  Future<void> _checkConnectivity() async {
    final connected = await _connectivityService.isConnected();
    setState(() => _isConnected = connected);
  }

  void _listenToConnectivity() {
    _connectivityService.connectivityStream.listen((result) {
      setState(() {
        _isConnected =
            result == ConnectivityResult.wifi ||
            result == ConnectivityResult.mobile ||
            result == ConnectivityResult.ethernet;
      });
    });
  }


  Future<void> _naviguerVersCreation({Note? note}) async {
    final noteService = context.read<NoteService>();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateNotePage(noteAModifier: note)),
    );

    if (result != null && result is Note) {
      if (note == null) {

        await noteService.addNote(result);
      } else {

        await noteService.updateNote(result);
      }
    }
  }

  Color hexToColor(String hex) {
    return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bloc-Notes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Icône statut connexion
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              _isConnected ? Icons.wifi : Icons.wifi_off,
              color: _isConnected ? Colors.green : Colors.red,
            ),
          ),
          // Bouton vers ApiNotesPage
          IconButton(
            icon: const Icon(Icons.cloud),
            tooltip: 'Notes API',
            onPressed: () {
              if (_isConnected) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ApiNotesPage()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      ' Hors ligne — Synchronisation indisponible',
                    ),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: Consumer<NoteService>(
        builder: (context, noteService, _) {
          final notes = noteService.notes;

          if (notes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_add, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune note\nAppuyez sur + pour commencer',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(

                color: hexToColor(note.couleur).withOpacity(0.4),
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  title: Text(
                    note.titre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (note.contenu.isNotEmpty)
                        Text(
                          note.contenu,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        note.dateCreation.toString().substring(
                          0,
                          16,
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await _naviguerVersCreation(note: note);
                      } else if (value == 'delete') {
                        await noteService.deleteNote(note.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Modifier')),
                      PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                    ],
                  ),
                  onTap: () => _naviguerVersCreation(note: note),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _naviguerVersCreation(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
