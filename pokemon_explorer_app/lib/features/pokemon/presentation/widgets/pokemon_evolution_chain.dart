import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/evolution_provider.dart';
import '../../domain/pokemon_model.dart';
import '../pokemon_detail_screen.dart';

class PokemonEvolutionChain extends ConsumerWidget {
  final int pokemonId;
  final Color themeColor;

  const PokemonEvolutionChain({
    super.key,
    required this.pokemonId,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evolutionState = ref.watch(pokemonEvolutionProvider(pokemonId));

    return evolutionState.when(
      loading: () => const Center(child: Padding(
        padding: EdgeInsets.all(24.0),
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black12),
      )),
      error: (err, _) => const SizedBox.shrink(), // ถ้าไม่มีวิวัฒนาการซ่อนไว้เลย
      data: (chain) {
        if (chain.length <= 1) return const SizedBox.shrink(); // ร่างเดียวโดดๆ ไม่ต้องโชว์ผัง

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Evolution Chain',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(chain.length * 2 - 1, (index) {
                  // สลับระหว่าง "รูปโปเกมอน" กับ "ลูกศรเชื่อม"
                  if (index.isEven) {
                    final pokemon = chain[index ~/ 2];
                    final isCurrent = pokemon.id == pokemonId;

                    return GestureDetector(
                      onTap: isCurrent ? null : () {
                        // กดแล้ววาร์ปไปหน้าดิวเทลของร่างนั้นได้เลย!
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => PokemonDetailScreen(pokemon: pokemon)),
                        );
                      },
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isCurrent ? themeColor : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                )
                              ],
                            ),
                            child: Image.network(pokemon.imageUrl, height: 60, width: 60, fit: BoxFit.contain),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                              color: isCurrent ? Colors.black87 : Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // ลูกศรเชื่อมระหว่างร่าง
                    return Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: themeColor.withValues(alpha: 0.4),
                    );
                  }
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}