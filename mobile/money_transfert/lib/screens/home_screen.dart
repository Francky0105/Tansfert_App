import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';
import 'login_screen.dart';
import 'transfer_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshBalance() async {
    setState(() => _isRefreshing = true);
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    final newBalance = await wallet.refreshBalance(auth.token!);
    if (newBalance != null) {
      await auth.updateBalance(newBalance);
    }
    setState(() => _isRefreshing = false);
  }

  @override
  void initState() {
    super.initState();
    _refreshBalance();
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text("MiniTransfer"),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: "Se déconnecter"),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBalance,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Bonjour, ${user?.name ?? ''}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text("Solde disponible", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      _isRefreshing
                          ? const CircularProgressIndicator()
                          : Text("${user?.balance ?? 0} FCFA", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text("Transférer de l'argent"),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TransferScreen()));
                  _refreshBalance();
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.history),
                label: const Text("Historique des transactions"),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}