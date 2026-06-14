import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'pokemon_controller.dart';
import 'pokemon_detail_screen.dart';
import '../domain/pokemon_model.dart';
import 'providers/favorite_provider.dart';
import 'widgets/pokemon_card.dart';
import 'widgets/pokemon_search_bar.dart';
import 'widgets/shimmer_card.dart';
import 'providers/bag_provider.dart';
import 'package:pokemon_explorer_app/features/battle/presentation/providers/draft_team_provider.dart';
import 'package:pokemon_explorer_app/features/battle/presentation/battle_screen.dart';
import 'providers/type_filter_provider.dart';
import 'widgets/pokemon_type_filter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(pokemonListControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildCatalogView(),
            _buildFavoritesView(),
            _buildBagView(),
            _buildArenaView(),
          ],
        ),
      ),
      bottomNavigationBar: _buildFloatingBottomNav(),
    );
  }

  // --- 1. หน้าจอแคตตาล็อก (Catalog View) ---
  Widget _buildCatalogView() {
    final pokemonState = ref.watch(pokemonListControllerProvider);
    final width = MediaQuery.of(context).size.width;
    final selectedType = ref.watch(typeFilterProvider); 

    final crossAxisCount = switch (width) {
      > 1600 => 8,
      > 1400 => 7,
      > 1200 => 6,
      > 900 => 5,
      > 700 => 4,
      _ => 2,
    };

    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverAppBar(
          backgroundColor: Color(0xFFF8FAFC),
          elevation: 0,
          scrolledUnderElevation: 0,
          pinned: true,
          expandedHeight: 110.0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            title: Text(
              'Pokédex',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 30,
                letterSpacing: -1.2,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: PokemonSearchBar(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 16, bottom: 8),
            child: PokemonTypeFilter(),
          ),
        ),

        pokemonState.when(
          loading: () => SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: width > 700 ? 0.85 : 0.76,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => const ShimmerCard(),
                childCount: crossAxisCount * 4,
              ),
            ),
          ),
          error: (err, _) => SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 60, color: Color.fromARGB(255, 255, 204, 38)),
                  const SizedBox(height: 16),
                  Text(
                    'Connection Error: $err',
                    style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          data: (pokemons) {
            final filteredPokemons = pokemons.where((p) {
              final matchesSearch = p.name.toLowerCase().contains(_searchQuery) ||
                                    p.id.toString().contains(_searchQuery);
            
              final matchesType = selectedType == 'All' || 
                  (p.types.isNotEmpty && p.types.any((t) => 
                      t.trim().toLowerCase() == selectedType.trim().toLowerCase()
                  ));

              return matchesSearch && matchesType;
            }).toList();

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 130),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: width > 700 ? 0.85 : 0.76,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pokemon = filteredPokemons[index];
                  final favoritesState = ref.watch(favoritePokemonProvider);
                  final favoriteList = favoritesState.value ?? [];
                  final isFavorite = favoriteList.any((p) => p.id == pokemon.id);

                  return PokemonCard(
                    pokemon: pokemon,
                    isFavorite: isFavorite,
                    heroTag: 'catalog_${pokemon.id}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PokemonDetailScreen(pokemon: pokemon),
                        ),
                      );
                    },
                    onFavoriteTap: () {
                      ref.read(favoritePokemonProvider.notifier).toggle(pokemon);
                    },
                  );
                }, childCount: filteredPokemons.length),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- 2. หน้าจอรายการโปรด (Favorites Tab) ---
  Widget _buildFavoritesView() {
    final favoriteState = ref.watch(favoritePokemonProvider);
    final width = MediaQuery.of(context).size.width;

    final crossAxisCount = switch (width) {
      > 1600 => 8,
      > 1400 => 7,
      > 1200 => 6,
      > 900 => 5,
      > 700 => 4,
      _ => 2,
    };

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverAppBar(
          backgroundColor: Color(0xFFF8FAFC),
          elevation: 0,
          scrolledUnderElevation: 0,
          pinned: true,
          expandedHeight: 110.0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            title: Text(
              'Favorites',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 30,
                letterSpacing: -1.2,
              ),
            ),
          ),
        ),
        favoriteState.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 255, 204, 38))),
          ),
          error: (err, _) => SliverFillRemaining(child: Center(child: Text('Error: $err'))),
          data: (favoritePokemons) {
            if (favoritePokemons.isEmpty) {
              return _buildEmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'No favorites yet',
                subtitle: 'Tap the heart icon on any Pokémon to save them here.',
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 130),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: width > 700 ? 0.85 : 0.76,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pokemon = favoritePokemons[index];

                  return PokemonCard(
                    pokemon: pokemon,
                    isFavorite: true,
                    heroTag: 'fav_${pokemon.id}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PokemonDetailScreen(pokemon: pokemon),
                        ),
                      );
                    },
                    onFavoriteTap: () {
                      ref.read(favoritePokemonProvider.notifier).toggle(pokemon);
                    },
                  );
                }, childCount: favoritePokemons.length),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- 3. หน้าจอกระเป๋าเป้ (Bag Tab) ---
  Widget _buildBagView() {
    final bagState = ref.watch(myBagProvider);
    final width = MediaQuery.of(context).size.width;

    final crossAxisCount = switch (width) {
      > 1600 => 8,
      > 1400 => 7,
      > 1200 => 6,
      > 900 => 5,
      > 700 => 4,
      _ => 2,
    };

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverAppBar(
          backgroundColor: Color(0xFFF8FAFC),
          elevation: 0,
          scrolledUnderElevation: 0,
          pinned: true,
          expandedHeight: 110.0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            title: Text(
              'My Bag',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 30,
                letterSpacing: -1.2,
              ),
            ),
          ),
        ),
        bagState.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 255, 204, 38))),
          ),
          error: (err, _) => SliverFillRemaining(child: Center(child: Text('Error: $err'))),
          data: (myPokemons) {
            if (myPokemons.isEmpty) {
              return _buildEmptyState(
                icon: Icons.backpack_outlined,
                title: 'Your bag is empty',
                subtitle: 'Explore the wilderness and catch some Pokémon first!',
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 130),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: width > 700 ? 0.85 : 0.76,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pokemon = myPokemons[index];
                  final favoritesState = ref.watch(favoritePokemonProvider);
                  final isFavorite = (favoritesState.value ?? []).any((p) => p.id == pokemon.id);

                  return PokemonCard(
                    pokemon: pokemon,
                    isFavorite: isFavorite,
                    heroTag: 'bag_${pokemon.id}',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PokemonDetailScreen(pokemon: pokemon),
                      ),
                    ),
                    onFavoriteTap: () => ref.read(favoritePokemonProvider.notifier).toggle(pokemon),
                  );
                }, childCount: myPokemons.length),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- 4. หน้าจอเลือกทีมสู้ (Arena Draft Tab) ---
  Widget _buildArenaView() {
    final bagState = ref.watch(myBagProvider);
    final draftTeam = ref.watch(draftTeamProvider);
    final width = MediaQuery.of(context).size.width;

    final crossAxisCount = switch (width) {
      > 1600 => 8,
      > 1400 => 7,
      > 1200 => 6,
      > 900 => 5,
      > 700 => 4,
      _ => 2,
    };

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverAppBar(
          backgroundColor: Color(0xFFF8FAFC),
          elevation: 0,
          scrolledUnderElevation: 0,
          pinned: true,
          expandedHeight: 110.0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            title: Text(
              'Arena Draft',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
                fontSize: 30,
                letterSpacing: -1.2,
              ),
            ),
          ),
        ),
        bagState.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 255, 204, 38))),
          ),
          error: (err, _) => SliverFillRemaining(child: Center(child: Text('Error: $err'))),
          data: (myPokemons) {
            if (myPokemons.length < 3) {
              return SliverFillRemaining(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD97706).withValues(alpha: 0.15),
                              blurRadius: 30,
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.gpp_maybe_rounded,
                          size: 70,
                          color: Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Not Enough Pokémon',
                        style: TextStyle(
                          fontSize: 22,
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You need at least 3 Pokémon in your bag to unlock the Battle Arena.\n(Current: ${myPokemons.length}/3)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF64748B),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Battle Squad',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: draftTeam.length == 3 
                                      ? const Color(0xFFDCFCE7) 
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${draftTeam.length} / 3 Selected',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: draftTeam.length == 3 
                                        ? const Color(0xFF16A34A) 
                                        : const Color(0xFF475569),
                                  ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(3, (index) {
                              final bool isFilled = index < draftTeam.length;
                              final pokemon = isFilled ? draftTeam[index] : null;
                              return _buildTeamSlot(pokemon);
                            }),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: draftTeam.length == 3
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => BattleScreen(
                                            playerTeam: draftTeam,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(255, 221, 182, 9),
                                disabledBackgroundColor: const Color(0xFFF1F5F9),
                                foregroundColor: Colors.white,
                                disabledForegroundColor: const Color(0xFF94A3B8),
                                elevation: draftTeam.length == 3 ? 6 : 0,
                                shadowColor: const Color.fromARGB(255, 255, 204, 38).withValues(alpha: 0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                draftTeam.length == 3 ? 'LAUNCH BATTLE ⚔️' : 'SELECT ${3 - draftTeam.length} MORE',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 130),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: width > 700 ? 0.85 : 0.76,
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final pokemon = myPokemons[index];
                      final isSelected = draftTeam.any((p) => p.id == pokemon.id);
                      final favoritesState = ref.watch(favoritePokemonProvider);
                      final isFavorite = (favoritesState.valueOrNull ?? []).any((p) => p.id == pokemon.id);

                      return Stack(
                        children: [
                          PokemonCard(
                            pokemon: pokemon,
                            isFavorite: isFavorite,
                            heroTag: 'draft_${pokemon.id}',
                            onTap: () => ref.read(draftTeamProvider.notifier).togglePokemon(pokemon),
                            onFavoriteTap: () => ref.read(favoritePokemonProvider.notifier).toggle(pokemon),
                          ),
                          if (isSelected)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F172A).withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color.fromARGB(255, 255, 204, 38),
                                      width: 3.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Color.fromARGB(255, 255, 204, 38),
                                        size: 32,
                                        weight: 4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }, childCount: myPokemons.length),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // --- ส่วนประกอบวิดเจ็ตย่อย: ช่องแสดงทีมต่อสู้ ---
  Widget _buildTeamSlot(PokemonModel? pokemon) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: pokemon != null ? Colors.white : const Color(0xFFF8FAFC),
        shape: BoxShape.circle,
        border: Border.all(
          color: pokemon != null ? const Color(0xFFFF5959) : const Color(0xFFCBD5E1),
          width: pokemon != null ? 2.5 : 1.5,
        ),
        boxShadow: pokemon != null
            ? [
                BoxShadow(
                  color: const Color.fromARGB(255, 255, 204, 38).withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: pokemon != null
          ? Center(
              child: Image.network(
                pokemon.imageUrl,
                height: 52,
                fit: BoxFit.contain,
              ),
            )
          : const Center(
              child: Icon(Icons.add_rounded, color: Color(0xFF94A3B8), size: 28),
            ),
    );
  }

  // --- ส่วนประกอบวิดเจ็ตย่อย: บอร์ดหน้าจอว่าง (Empty State) ---
  Widget _buildEmptyState({required IconData icon, required String title, required String subtitle}) {
    return SliverFillRemaining(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72, color: const Color(0xFFCBD5E1)),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  // --- ส่วนแผงเมนูด้านล่าง (Floating Premium Navigation Bar) ---
  Widget _buildFloatingBottomNav() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.25),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(icon: Icons.catching_pokemon, label: 'Pokedex', index: 0),
              _buildNavItem(icon: Icons.favorite_rounded, label: 'Favorites', index: 1),
              _buildNavItem(icon: Icons.backpack_rounded, label: 'Bag', index: 2),
              _buildNavItem(icon: Icons.bolt_rounded, label: 'Arena', index: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.fastOutSlowIn,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color.fromARGB(255, 255, 204, 38) : const Color.fromARGB(255, 148, 163, 184),
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}