// lib/screens/pokemon_screen.dart

import 'package:flutter/material.dart';

import '../models/pokemon_model.dart';
import '../services/api_service.dart';
import '../widgets/error_card.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _apiService = ApiService();
  final _controller = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  ApiErrorType? _errorType;
  PokemonModel? _pokemon;

  // Mapeamento de tipos para cores
  static const Map<String, Color> _typeColors = {
    'fire': Color(0xFFFF6B35),
    'water': Color(0xFF4A90D9),
    'grass': Color(0xFF56C26A),
    'electric': Color(0xFFFFD93D),
    'psychic': Color(0xFFFF6B9D),
    'ice': Color(0xFF74D7D7),
    'dragon': Color(0xFF7B68EE),
    'dark': Color(0xFF705848),
    'fairy': Color(0xFFEE99AC),
    'normal': Color(0xFFA8A878),
    'fighting': Color(0xFFC03028),
    'flying': Color(0xFF6890F0),
    'poison': Color(0xFFA040A0),
    'ground': Color(0xFFE0C068),
    'rock': Color(0xFFB8A038),
    'bug': Color(0xFFA8B820),
    'ghost': Color(0xFF705898),
    'steel': Color(0xFFB8B8D0),
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _buscarPokemon() async {
    setState(() {
      _isLoading = true;
      _pokemon = null;
      _errorMessage = null;
      _errorType = null;
    });

    final result = await _apiService.buscarPokemon(_controller.text);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _pokemon = result.data;
      } else {
        _errorMessage = result.errorMessage;
        _errorType = result.errorType;
      }
    });
  }

  Color _typeColor(String type) =>
      _typeColors[type] ?? const Color(0xFF68A090);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFCC0000), Color(0xFFFF4444)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Text('⚡', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'PokéDex',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Powered by PokéAPI',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Nome ou número do Pokémon',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'pikachu  ou  25',
                      prefixIcon: const Icon(Icons.catching_pokemon),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                    ),
                    onSubmitted: (_) => _buscarPokemon(),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _buscarPokemon,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCC0000),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
              ],
            ),

            // Sugestões rápidas
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['pikachu', 'charizard', 'mewtwo', 'eevee', '1']
                  .map(
                    (nome) => ActionChip(
                      label: Text(nome),
                      onPressed: () {
                        _controller.text = nome;
                        _buscarPokemon();
                      },
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 20),

            // Erro
            if (_errorMessage != null)
              ErrorCard(
                message: _errorMessage!,
                errorType: _errorType,
                onRetry: _buscarPokemon,
              ),

            // Resultado
            if (_pokemon != null) _buildPokemonCard(_pokemon!),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonCard(PokemonModel p) {
    final primaryTypeColor = _typeColor(p.types.first);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header com sprite
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primaryTypeColor.withOpacity(0.8),
                  primaryTypeColor.withOpacity(0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text(
                  '#${p.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (p.spriteUrl.isNotEmpty)
                  Image.network(
                    p.spriteUrl,
                    height: 120,
                    width: 120,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.catching_pokemon,
                      size: 80,
                      color: Colors.white54,
                    ),
                  )
                else
                  const Icon(Icons.catching_pokemon,
                      size: 80, color: Colors.white54),
                Text(
                  p.formattedName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          // Detalhes
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tipos
                Row(
                  children: p.types
                      .map(
                        (type) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: _typeColor(type),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            type.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),

                // Medidas
                Row(
                  children: [
                    _buildInfoTile('Altura', p.formattedHeight, Icons.height),
                    const SizedBox(width: 12),
                    _buildInfoTile('Peso', p.formattedWeight,
                        Icons.monitor_weight_outlined),
                    const SizedBox(width: 12),
                    _buildInfoTile('Exp. Base',
                        p.baseExperience.toString(), Icons.star_outline),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),

                // Habilidades
                Text(
                  'Habilidades',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: p.abilities
                      .map(
                        (a) => Chip(
                          label: Text(
                            a.replaceAll('-', ' '),
                            style: const TextStyle(fontSize: 12),
                          ),
                          avatar: const Icon(Icons.auto_awesome, size: 14),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),

                // Status base
                Text(
                  'Status Base',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...p.stats.entries.map(
                  (e) => _buildStatBar(e.key, e.value, primaryTypeColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14)),
            Text(label,
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBar(String stat, int value, Color color) {
    final labels = {
      'hp': 'HP',
      'attack': 'Ataque',
      'defense': 'Defesa',
      'special-attack': 'Atq. Esp.',
      'special-defense': 'Def. Esp.',
      'speed': 'Velocidade',
    };
    final label = labels[stat] ?? stat;
    final percentage = (value / 255).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              value.toString(),
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 8,
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}