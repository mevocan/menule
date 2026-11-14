import 'package:flutter/material.dart';

import '../api.dart';
import '../session.dart';
import '../theme.dart';

/// Giriş yap / Kayıt ol on one screen; the link at the bottom switches between them.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.session});

  final Session session;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _restaurant = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _register = false;
  bool _pending = false;
  bool _showPassword = false;
  String _error = '';
  Map<String, String> _fields = {};

  @override
  void dispose() {
    for (final c in [_name, _restaurant, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = '';
      _fields = {};
    });
    if (!_form.currentState!.validate()) return;

    setState(() => _pending = true);
    try {
      if (_register) {
        await widget.session.register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          restaurantName: _restaurant.text.trim(),
        );
      } else {
        await widget.session.login(_email.text.trim(), _password.text);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _fields = e.fields;
        _error = e.fields.isEmpty ? e.message : '';
      });
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  String? _required(String? v, String message) => (v == null || v.trim().isEmpty) ? message : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            children: [
              Text('Menüle', style: T.wordmark),
              const SizedBox(height: 48),
              Text(_register ? 'Menünüzü oluşturun' : 'Giriş yapın', style: T.h1),
              const SizedBox(height: 8),
              Text(
                _register
                    ? 'Kâğıt menünüzün fotoğrafını çekin ya da ürünleri kendiniz yazın. Ücretsiz.'
                    : 'Menünüzü düzenlemek için hesabınıza girin.',
                style: archivo(16, color: C.graphite2, height: 1.5),
              ),
              const SizedBox(height: 32),
              if (_error.isNotEmpty) ...[Notice(_error), const SizedBox(height: 20)],
              if (_register) ...[
                _field(
                  'Restoran adı',
                  _restaurant,
                  field: 'restaurant_name',
                  helper: 'Menünün başında görünür.',
                  validator: (v) => _required(v, 'Restoranınızın adını yazın.'),
                ),
                _field('Adınız', _name, field: 'name', validator: (v) => _required(v, 'Adınızı yazın.')),
              ],
              _field(
                'E-posta',
                _email,
                field: 'email',
                keyboard: TextInputType.emailAddress,
                validator: (v) => _required(v, 'E-posta adresinizi yazın.'),
              ),
              _field(
                'Şifre',
                _password,
                field: 'password',
                obscure: !_showPassword,
                helper: _register ? 'En az 8 karakter.' : null,
                suffix: IconButton(
                  tooltip: _showPassword ? 'Şifreyi gizle' : 'Şifreyi göster',
                  icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Şifrenizi yazın.';
                  if (_register && v.length < 8) return 'Şifre en az 8 karakter olmalı.';
                  return null;
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _pending ? null : _submit,
                child: Text(_pending
                    ? (_register ? 'Hesap açılıyor…' : 'Giriş yapılıyor…')
                    : (_register ? 'Kayıt ol' : 'Giriş yap')),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_register ? 'Hesabınız var mı?' : 'Hesabınız yok mu?', style: archivo(15, color: C.graphite2)),
                  TextButton(
                    onPressed: _pending
                        ? null
                        : () => setState(() {
                              _register = !_register;
                              _error = '';
                              _fields = {};
                            }),
                    child: Text(_register ? 'Giriş yapın' : 'Kayıt olun'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    required String field,
    String? helper,
    TextInputType? keyboard,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
    void Function(String)? onSubmitted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.label),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            obscureText: obscure,
            autocorrect: !obscure && keyboard == null,
            textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
            onFieldSubmitted: onSubmitted,
            validator: validator,
            style: T.body,
            decoration: InputDecoration(helperText: helper, errorText: _fields[field], suffixIcon: suffix),
          ),
        ],
      ),
    );
  }
}
