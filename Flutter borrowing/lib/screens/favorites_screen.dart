import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/favorites/favorites_cubit.dart';
import '../cubits/theme/theme_cubit.dart';
import 'book_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => FavoritesScreenState();
}

class FavoritesScreenState extends State<FavoritesScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);
  late final FavoritesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = FavoritesCubit()..loadFavorites();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void refresh() {
    _cubit.loadFavorites();
  }

  Map<String, dynamic> _extractBook(dynamic rawItem) {
    if (rawItem is Map) {
      final map = Map<String, dynamic>.from(rawItem);
      if (map['book'] is Map) {
        return Map<String, dynamic>.from(map['book'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _cubit,
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: _primaryTeal,
              foregroundColor: Colors.white,
              title: Text(
                'favorites'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  tooltip: 'toggle_theme'.tr(),
                  onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                ),
                IconButton(
                  icon: const Icon(Icons.language),
                  tooltip: 'change_language'.tr(),
                  onPressed: () {
                    final nextLocale = context.locale.languageCode == 'ar'
                        ? const Locale('en')
                        : const Locale('ar');
                    context.setLocale(nextLocale);
                  },
                ),
              ],
            ),
            body: BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, state) {
                if (state is FavoritesLoading || state is FavoritesInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                }

                if (state is FavoritesFailure) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red.shade600,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.errMessage.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<FavoritesCubit>().loadFavorites(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryTeal,
                              foregroundColor: Colors.white,
                            ),
                            child: Text('retry'.tr()),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final loaded = state as FavoritesLoaded;

                if (loaded.favorites.isEmpty) {
                  return Center(child: Text('no_favorites'.tr()));
                }

                return RefreshIndicator(
                  color: _primaryTeal,
                  onRefresh: () async =>
                      context.read<FavoritesCubit>().loadFavorites(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: loaded.favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final book = _extractBook(loaded.favorites[index]);
                      final title = book['title']?.toString() ?? '';
                      final author = book['author']?.toString() ?? '';
                      final price = book['price']?.toString() ?? '0';
                      final bookId = book['id'] is int
                          ? book['id'] as int
                          : int.tryParse(book['id']?.toString() ?? '') ?? 0;

                      return Card(
                        elevation: 1,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BookDetailScreen(book: book),
                              ),
                            );
                            if (context.mounted) {
                              context.read<FavoritesCubit>().loadFavorites();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: _primaryTeal.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book_rounded,
                                    color: _primaryTeal,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$author  •  $price',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: bookId > 0
                                      ? () => context
                                            .read<FavoritesCubit>()
                                            .removeFavorite(bookId)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
