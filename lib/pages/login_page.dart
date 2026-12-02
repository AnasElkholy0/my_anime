import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool signUp}) async {
    final user = _username.text.trim();
    final pass = _password.text;
    if (user.isEmpty || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a username and a password of at least 6 characters.')));
      return;
    }
    setState(() => _busy = true);
    if (signUp) {
      final message = await AuthService.instance.signUp(user, pass);
      if (!mounted) return;
      if (message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created')));
      }
    } else {
      final success = await AuthService.instance.logIn(user, pass);
      if (!mounted) return;
      if (!success) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wrong username or password')));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 600;
    return Scaffold(
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 430 : 500), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.auto_awesome, size: 64, color: Color(0xFFB49AFF)),
          const SizedBox(height: 14),
          Text('MYANIME', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 4)),
          const SizedBox(height: 8),
          Text('Your next favorite story starts here.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white60)),
          const SizedBox(height: 38),
          TextField(controller: _username, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 14),
          TextField(controller: _password, obscureText: _obscure, onSubmitted: (_) => _submit(signUp: false), decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : () => _submit(signUp: false), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)), child: _busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Log in')),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: _busy ? null : () => _submit(signUp: true), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)), child: const Text('Create account')),
          const SizedBox(height: 20),
          const Text('Educational demo: account details are stored locally on this device and are not secure authentication.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
        ]),
      ))),
    );
  }
}
