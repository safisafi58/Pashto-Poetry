import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../models/poem.dart';
import '../services/poetry_service.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = PoetryService();
  final _search = TextEditingController();
  final Set<String> _favorites = {};
  String _category = 'ټول';
  int _tab = 0;
  bool _dark = true;
  bool _favoritesLoaded = false;
  static const _categories = ['ټول', 'غزل', 'مینه', 'تصوفي', 'ازاد شعر', 'حماسي'];

  @override
  void initState() { super.initState(); _loadFavorites(); }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favorites.addAll(prefs.getStringList('favorite_poems') ?? []);
      _favoritesLoaded = true;
    });
  }

  Future<void> _toggleFavorite(Poem poem) async {
    setState(() {
      if (!_favorites.add(poem.id)) _favorites.remove(poem.id);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_poems', _favorites.toList());
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<List<Poem>>(
            stream: _service.watchPoems(),
            builder: (context, snapshot) {
              final all = snapshot.data ?? <Poem>[];
              final query = _search.text.trim().toLowerCase();
              final visible = all.where((poem) {
                final categoryOk = _category == 'ټول' || poem.category == _category;
                final favoriteOk = _tab == 0 || _favorites.contains(poem.id);
                final queryOk = query.isEmpty || poem.title.toLowerCase().contains(query) ||
                    poem.poet.toLowerCase().contains(query) || poem.text.toLowerCase().contains(query);
                return categoryOk && favoriteOk && queryOk;
              }).toList();
              return Column(children: [
                _Header(dark: _dark, onTheme: () => setState(() => _dark = !_dark)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: TextField(
                    controller: _search, textDirection: TextDirection.rtl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'شعر، شاعر یا سرلیک ولټوئ...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true, fillColor: Theme.of(context).cardTheme.color,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                if (_tab == 0)
                  SizedBox(height: 48, child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 14), scrollDirection: Axis.horizontal,
                    children: _categories.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(label: Text(item), selected: _category == item,
                        selectedColor: AppTheme.pink.withOpacity(.2),
                        onSelected: (_) => setState(() => _category = item)),
                    )).toList(),
                  ))
                else
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: Align(alignment: Alignment.centerRight,
                      child: Text('ستاسې خوښې شوې شاعري', textDirection: TextDirection.rtl,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
                  ),
                Expanded(
                  child: snapshot.hasError
                    ? const Center(child: Text('د شعرونو په لوستلو کې ستونزه راغله.'))
                    : !snapshot.hasData || !_favoritesLoaded
                      ? const Center(child: CircularProgressIndicator())
                      : visible.isEmpty ? _EmptyState(isFavorites: _tab == 1)
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            if (_tab == 0 && query.isEmpty && _category == 'ټول' && all.isNotEmpty)
                              _WelcomeCard(count: all.length),
                            ...visible.map((poem) => _PoemCard(
                              poem: poem, favorite: _favorites.contains(poem.id),
                              onFavorite: () => _toggleFavorite(poem))),
                          ],
                        ),
                ),
              ]);
            },
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab, onDestinationSelected: (value) => setState(() => _tab = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: 'شاعري'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'خوښې'),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dark, required this.onTheme});
  final bool dark;
  final VoidCallback onTheme;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.fromLTRB(22, 18, 18, 24),
    decoration: const BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0xFFB83280), Color(0xFF702B91), Color(0xFF39245F)]),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
    child: Row(children: [
      Container(width: 52, height: 52,
        decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(17)),
        child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 29)),
      const SizedBox(width: 13),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('د پښتو شعرونو نړۍ', textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
        SizedBox(height: 3),
        Text('د احساساتو او ښکلو الفاظو کور', textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
      IconButton(onPressed: onTheme,
        icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: Colors.white)),
    ]),
  );
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 17), padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: AppTheme.pink.withOpacity(.10),
      borderRadius: BorderRadius.circular(22), border: Border.all(color: AppTheme.pink.withOpacity(.18))),
    child: Row(children: [
      const Icon(Icons.local_florist_rounded, color: AppTheme.pink, size: 32),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        const Text('د شعر په نړۍ کې ورک شئ', textDirection: TextDirection.rtl,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        Text('$count ښکلي شعرونه ستاسو په تمه دي', textDirection: TextDirection.rtl,
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
      ])),
    ]),
  );
}

class _PoemCard extends StatelessWidget {
  const _PoemCard({required this.poem, required this.favorite, required this.onFavorite});
  final Poem poem;
  final bool favorite;
  final VoidCallback onFavorite;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 13), clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: () => _openPoem(context), child: Padding(
      padding: const EdgeInsets.fromLTRB(17, 15, 17, 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconButton(visualDensity: VisualDensity.compact, onPressed: onFavorite,
            icon: Icon(favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? AppTheme.pink : Theme.of(context).iconTheme.color)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.pink.withOpacity(.12), borderRadius: BorderRadius.circular(30)),
            child: Text(poem.category, textDirection: TextDirection.rtl,
              style: const TextStyle(color: AppTheme.pink, fontSize: 11, fontWeight: FontWeight.bold))),
        ]),
        Text(poem.title, textDirection: TextDirection.rtl, textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('د ' + poem.poet + ' لیکنه', textDirection: TextDirection.rtl, textAlign: TextAlign.right,
          style: const TextStyle(color: AppTheme.pink, fontSize: 12)),
        const SizedBox(height: 12),
        Text(poem.text, maxLines: 3, overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center, textDirection: TextDirection.rtl,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.9)),
        const SizedBox(height: 9),
        const Align(alignment: Alignment.centerLeft,
          child: Text('بشپړ شعر ولولئ  ←', style: TextStyle(color: AppTheme.pink, fontSize: 12, fontWeight: FontWeight.bold))),
      ]),
    )),
  );

  void _openPoem(BuildContext context) {
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => DraggableScrollableSheet(
        expand: false, initialChildSize: .78, maxChildSize: .95,
        builder: (context, controller) => ListView(controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 34), children: [
            Text(poem.category, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.pink)),
            const SizedBox(height: 10),
            Text(poem.title, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            Text('د ' + poem.poet + ' لیکنه', textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.pink)),
            const SizedBox(height: 25),
            SelectableText(poem.text, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 2.15)),
            const SizedBox(height: 25),
            OutlinedButton.icon(
              onPressed: () => Share.share(poem.title + '\nد ' + poem.poet + ' لیکنه\n\n' + poem.text),
              icon: const Icon(Icons.share_rounded), label: const Text('شعر شریک کړئ')),
          ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isFavorites});
  final bool isFavorites;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(30),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(isFavorites ? Icons.favorite_border_rounded : Icons.auto_stories_outlined,
        size: 55, color: AppTheme.pink.withOpacity(.65)),
      const SizedBox(height: 13),
      Text(isFavorites ? 'تر اوسه مو کوم شعر خوښ کړی نه دی.' : 'تر اوسه شعرونه نشته. ژر به نوي شعرونه اضافه شي.',
        textAlign: TextAlign.center, textDirection: TextDirection.rtl),
    ]),
  ));
}
