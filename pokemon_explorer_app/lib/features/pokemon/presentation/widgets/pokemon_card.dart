import 'package:flutter/material.dart';
import '../../domain/pokemon_model.dart';

class PokemonCard extends StatefulWidget {
  final PokemonModel pokemon;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final String heroTag;

  const PokemonCard({
    super.key,
    required this.pokemon,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    required this.heroTag,
  });

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final primaryColor = _getTypeColor(
      widget.pokemon.types.isNotEmpty ? widget.pokemon.types.first : '',
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.identity()..translate(0.0, _hovered ? -8.0 : 0.0),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: _hovered ? 12 : 4,
          shadowColor: Colors.black12,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(.12),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '#${widget.pokemon.id.toString().padLeft(3, '0')}',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),

                          InkWell(
                            onTap: widget.onFavoriteTap,
                            child: Icon(
                              widget.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: widget.isFavorite
                                  ? Colors.red
                                  : Colors.grey,
                              size: 20,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        _capitalize(widget.pokemon.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: widget.pokemon.types
                            .map(
                              (type) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTypeColor(type),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  type,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      const Spacer(),

                      Center(
                        child: Hero(
                          tag: widget.heroTag,
                          child: Image.network(
                            widget.pokemon.imageUrl,
                            height: 130,
                            fit: BoxFit.contain,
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
      ),
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'grass':
        return const Color(0xFF74CB48);

      case 'fire':
        return const Color(0xFFF57D31);

      case 'water':
        return const Color(0xFF6493EB);

      case 'electric':
        return const Color(0xFFF9CF30);

      case 'poison':
        return const Color(0xFFA43E9E);

      case 'bug':
        return const Color(0xFFA7B723);

      case 'normal':
        return const Color(0xFFAAA67F);

      case 'flying':
        return const Color(0xFFA891EC);

      default:
        return const Color(0xFF6C79DB);
    }
  }
}
