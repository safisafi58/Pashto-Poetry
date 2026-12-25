import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/poem.dart';
import '../services/poetry_service.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _auth = FirebaseAuth.instance;
  final _service = PoetryService();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await _auth.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'ننوتل بریالي نه شول')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addPoem() async {
    final title = TextEditingController();
    final poet = TextEditingController();
    final category = TextEditingController(text: 'غزل');
    final text = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('نوی شعر اضافه کړه'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(title, 'د شعر سرلیک'),
                _field(poet, 'د شاعر نوم'),
                _field(category, 'کټګوري'),
                _field(text, 'شعر ولیکه', maxLines: 7),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('لغوه')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true);
            },
            child: const Text('ثبتول'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await _service.savePoem(Poem(
        id: '',
        title: title.text.trim(),
        poet: poet.text.trim(),
        category: category.text.trim(),
        text: text.text.trim(),
      ));
    }
    title.dispose();
    poet.dispose();
    category.dispose();
    text.dispose();
  }

  Widget _field(TextEditingController controller, String label, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (value) => value == null || value.trim().isEmpty ? 'دا برخه ډکه کړه' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د پښتو شعرونو اډمین')),
      body: StreamBuilder<User?>(
        stream: _auth.authStateChanges(),
        builder: (context, authSnapshot) {
          if (authSnapshot.data == null) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.admin_panel_settings_rounded, size: 52, color: AppTheme.pink),
                          const SizedBox(height: 16),
                          const Text('اډمین ته ننوتل'),
                          const SizedBox(height: 16),
                          TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(labelText: 'Email')),
                          const SizedBox(height: 12),
                          TextField(controller: _password, obscureText: true,
                              decoration: const InputDecoration(labelText: 'Password')),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _busy ? null : _login,
                              child: _busy ? const CircularProgressIndicator() : const Text('ننوتل'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _addPoem,
                    icon: const Icon(Icons.add),
                    label: const Text('نوی شعر اضافه کړه'),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Poem>>(
                  stream: _service.watchPoems(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final poems = snapshot.data!;
                    if (poems.isEmpty) return const Center(child: Text('تر اوسه شعرونه نشته'));
                    return ListView.builder(
                      itemCount: poems.length,
                      itemBuilder: (context, index) {
                        final poem = poems[index];
                        return ListTile(
                          title: Text(poem.title, textDirection: TextDirection.rtl),
                          subtitle: Text(poem.poet, textDirection: TextDirection.rtl),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _service.deletePoem(poem.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              TextButton.icon(
                onPressed: () => _auth.signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('وتل'),
              ),
            ],
          );
        },
      ),
    );
  }
}
