import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(const RickAndMortyApp());
}

class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rick and Morty',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141517),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF42B4CA),
          secondary: Color(0xFF97CE4C),
        ),
      ),
      home: const CharactersScreen(),
    );
  }
}

class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String imageUrl;

  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.imageUrl,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      status: json['status'] as String? ?? 'unknown',
      species: json['species'] as String? ?? 'Unknown',
      gender: json['gender'] as String? ?? 'Unknown',
      imageUrl: json['image'] as String? ?? '',
    );
  }
}

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Character> _characters = [];
  bool _isLoading = true;
  String _query = '';

  static const List<Character> _fallbackCharacters = [
    Character(
      id: 1,
      name: 'Rick Sanchez',
      status: 'Alive',
      species: 'Human',
      gender: 'Male',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
    ),
    Character(
      id: 2,
      name: 'Morty Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Male',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/2.jpeg',
    ),
    Character(
      id: 3,
      name: 'Summer Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Female',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/3.jpeg',
    ),
    Character(
      id: 4,
      name: 'Beth Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Female',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/4.jpeg',
    ),
    Character(
      id: 24,
      name: 'Antenna Morty',
      status: 'Alive',
      species: 'Human',
      gender: 'Male',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/24.jpeg',
    ),
    Character(
      id: 25,
      name: 'Antenna Rick',
      status: 'unknown',
      species: 'Human',
      gender: 'Male',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/25.jpeg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchCharacters('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCharacters(String nameQuery) async {
    setState(() {
      _isLoading = true;
      _query = nameQuery.trim();
    });

    final uri = _query.isEmpty
        ? Uri.parse('https://rickandmortyapi.com/api/character')
        : Uri.parse(
            'https://rickandmortyapi.com/api/character/?name=${Uri.encodeComponent(_query)}',
          );

    try {
      final client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        final results = (decoded['results'] as List<dynamic>? ?? [])
            .map((e) => Character.fromJson(e as Map<String, dynamic>))
            .toList();

        setState(() {
          _characters = results;
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _characters = [];
          _isLoading = false;
        });
      } else {
        _applyFallback();
      }
    } catch (_) {
      if (!mounted) return;
      _applyFallback();
    }
  }

  void _applyFallback() {
    final filtered = _query.isEmpty
        ? _fallbackCharacters
        : _fallbackCharacters
              .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
              .toList();

    setState(() {
      _characters = filtered;
      _isLoading = false;
    });
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return const Color(0xFF55CC44);
      case 'dead':
        return const Color(0xFFD63D2E);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return 'Unknown';
    return status[0].toUpperCase() + status.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF141517),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.chevron_left, size: 28),
        ),
        title: const Text(
          'Rick and Morty',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _fetchCharacters,
              decoration: InputDecoration(
                hintText: 'Search Name',
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () {
                          _searchController.clear();
                          _fetchCharacters('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF24262B),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _characters.isEmpty
                ? const Center(
                    child: Text(
                      'Nothing found...',
                      style: TextStyle(fontSize: 16, color: Colors.white54),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: _characters.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _characters[index];
                      return _CharacterCard(
                        character: item,
                        statusColor: _statusColor(item.status),
                        statusLabel: _formatStatus(item.status),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final Character character;
  final Color statusColor;
  final String statusLabel;

  const _CharacterCard({
    required this.character,
    required this.statusColor,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF24262B),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          SizedBox(
            width: 108,
            height: 108,
            child: Image.network(
              character.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF31343C),
                child: const Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.white38,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Species:',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white38,
                              ),
                            ),
                            Text(
                              character.species,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gender:',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white38,
                            ),
                          ),
                          Text(
                            character.gender,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
