import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/home/home_cubit.dart';
import '../cubits/theme/theme_cubit.dart';
import '../utils/auth_helper.dart';
import 'book_detail_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  final String role;
  final void Function(Map<String, dynamic> book)? onBookTap;

  const HomeScreen({super.key, this.role = 'user', this.onBookTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryName(BuildContext context, Map<String, dynamic> category) {
    final isArabic = context.locale.languageCode == 'ar';
    final ar = category['name_ar']?.toString() ?? '';
    final en = category['name_en']?.toString() ?? '';
    if (isArabic) {
      return ar.isNotEmpty ? ar : en;
    }
    return en.isNotEmpty ? en : ar;
  }

  void _openBookDetail(BuildContext context, Map<String, dynamic> book) {
    if (widget.onBookTap != null) {
      widget.onBookTap!(book);
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)));
  }

  void _triggerSearch(BuildContext context, {int? categoryId}) {
    final query = _searchController.text.trim();
    final cubit = context.read<HomeCubit>();
    try {
      (cubit as dynamic).loadHomeData(
        categoryId: categoryId,
        search: query.isEmpty ? null : query,
      );
    } catch (_) {
      cubit.loadHomeData(categoryId: categoryId);
    }
  }

  List<dynamic> _filterBooksFallback(List<dynamic> books, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return books;
    return books.where((raw) {
      final map = raw is Map<String, dynamic>
          ? raw
          : Map<String, dynamic>.from(raw as Map);
      final title = map['title']?.toString().toLowerCase() ?? '';
      final author = map['author']?.toString().toLowerCase() ?? '';
      final catName = map['category'] is Map
          ? ((map['category']['name_ar']?.toString().toLowerCase() ?? '') +
                ' ' +
                (map['category']['name_en']?.toString().toLowerCase() ?? '') +
                ' ' +
                (map['category']['name']?.toString().toLowerCase() ?? ''))
          : (map['category_name']?.toString().toLowerCase() ?? '');
      return title.contains(q) || author.contains(q) || catName.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return BlocProvider(
      create: (_) => HomeCubit()..loadHomeData(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: _primaryTeal,
              foregroundColor: Colors.white,
              title: Text(
                widget.role == 'admin'
                    ? 'admin_dashboard'.tr()
                    : 'home_title'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  tooltip: isArabic ? 'الإشعارات' : 'Notifications',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NotificationsScreen(
                          isAdmin: widget.role == 'admin',
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'logout'.tr(),
                  onPressed: () => performLogout(context),
                ),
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
            body: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading || state is HomeInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                }

                if (state is HomeFailure) {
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
                            state.errMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<HomeCubit>().loadHomeData(),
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

                final loaded = state as HomeLoaded;
                final displayedBooks = _filterBooksFallback(
                  loaded.books,
                  _searchController.text,
                );

                return RefreshIndicator(
                  color: _primaryTeal,
                  onRefresh: () async {
                    _triggerSearch(
                      context,
                      categoryId: loaded.selectedCategoryId,
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: isArabic
                                ? 'ابحث باسم الكتاب، المؤلف، أو التصنيف...'
                                : 'Search by book, author, or category...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                      _triggerSearch(
                                        context,
                                        categoryId: loaded.selectedCategoryId,
                                      );
                                    },
                                  ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {});
                            _triggerSearch(
                              context,
                              categoryId: loaded.selectedCategoryId,
                            );
                          },
                          onSubmitted: (_) {
                            _triggerSearch(
                              context,
                              categoryId: loaded.selectedCategoryId,
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height: 54,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemCount: loaded.categories.length + 1,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              final isSelected =
                                  loaded.selectedCategoryId == null;
                              return ChoiceChip(
                                label: Text('all_categories'.tr()),
                                selected: isSelected,
                                selectedColor: _primaryTeal,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : null,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    _triggerSearch(context, categoryId: null),
                              );
                            }

                            final category = loaded.categories[index - 1];
                            final categoryMap = category is Map<String, dynamic>
                                ? category
                                : Map<String, dynamic>.from(category as Map);
                            final int? catId = categoryMap['id'] is int
                                ? categoryMap['id'] as int
                                : int.tryParse(
                                    categoryMap['id']?.toString() ?? '',
                                  );
                            final isSelected =
                                loaded.selectedCategoryId == catId;

                            return ChoiceChip(
                              label: Text(_categoryName(context, categoryMap)),
                              selected: isSelected,
                              selectedColor: _primaryTeal,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) =>
                                  _triggerSearch(context, categoryId: catId),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: displayedBooks.isEmpty
                            ? Center(child: Text('no_books'.tr()))
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  6,
                                  16,
                                  20,
                                ),
                                itemCount: displayedBooks.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final rawBook = displayedBooks[index];
                                  final book = rawBook is Map<String, dynamic>
                                      ? rawBook
                                      : Map<String, dynamic>.from(
                                          rawBook as Map,
                                        );
                                  final title = book['title']?.toString() ?? '';
                                  final author =
                                      book['author']?.toString() ?? '';
                                  final price =
                                      book['price']?.toString() ?? '0';
                                  final quantity =
                                      book['quantity']?.toString() ?? '0';

                                  return Card(
                                    elevation: 1,
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: InkWell(
                                      onTap: () =>
                                          _openBookDetail(context, book),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 52,
                                              height: 64,
                                              decoration: BoxDecoration(
                                                color: _primaryTeal.withValues(
                                                  alpha: 0.14,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.menu_book_rounded,
                                                color: _primaryTeal,
                                                size: 28,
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
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '$author  •  ${'available'.tr()}: $quantity',
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      color: isDark
                                                          ? Colors.grey.shade400
                                                          : Colors
                                                                .grey
                                                                .shade700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              price,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: _primaryTeal,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(Icons.chevron_right),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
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
