import 'package:flutter/material.dart';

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
  String _category = 'ټول';
  bool _dark = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('د پښتو شعرونو نړۍ',
              style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(
              tooltip: 'Theme',
              onPressed: () => setState(() => _dark = !_dark),
              icon: Icon(_dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: TextField(
                  controller: _search,
                  textDirection: TextDirection.rtl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'شعر، شاعر یا سرلیک ولټوئ...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Theme.of(context).cardTheme.color,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: ['ټول', 'غزل', 'مینه', 'تصوفي', 'ازاد شعر']
                      .map((item) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(item),
                              selected: _category == item,
                              selectedColor: AppTheme.pink.withValues(alpha: .22),
                              onSelected: (_) => setState(() => _category = item),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<List<Poem>>(
                  stream: _service.watchPoems(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(child: Text('د شعرونو په لوستلو کې ستونزه راغله.'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final query = _search.text.trim().toLowerCase();
                    final poems = snapshot.data!.where((poem) {
                      final matchesCategory = _category == 'ټول' || poem.category == _category;
                      final matchesQuery = query.isEmpty ||
                          poem.title.toLowerCase().contains(query) ||
                          poem.poet.toLowerCase().contains(query) ||
                          poem.text.toLowerCase().contains(query);
                      return matchesCategory && matchesQuery;
                    }).toList();

                    if (poems.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Text('تر اوسه شعرونه نشته. ژر به نوي شعرونه اضافه شي.',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: poems.length,
                      itemBuilder: (context, index) => _PoemCard(poem: poems[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoemCard extends StatelessWidget {
  const _PoemCard({required this.poem});
  final Poem poem;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(poem.title, textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(poem.poet, textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.pink)),
                  const SizedBox(height: 22),
                  SelectableText(poem.text,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 2)),
                ],
              ),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(poem.title, textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(poem.poet, textAlign: TextAlign.right,
                  style: TextStyle(color: AppTheme.pink)),
              const SizedBox(height: 12),
              Text(poem.text, maxLines: 3, overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.8)),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(poem.category,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.pink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
