import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    context.read<WalletProvider>().loadHistory(auth.token!);
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final currentUserId = context.watch<AuthProvider>().user?.id;
    final dateFormat = DateFormat('dd/MM/yyyy à HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text("Historique")),
      body: wallet.isLoading
          ? const Center(child: CircularProgressIndicator())
          : wallet.history.isEmpty
              ? const Center(child: Text("Aucune transaction pour l'instant"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: wallet.history.length,
                  itemBuilder: (context, index) {
                    final tx = wallet.history[index];
                    final isSent = tx.senderId == currentUserId;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(isSent ? Icons.arrow_upward : Icons.arrow_downward, color: isSent ? Colors.red : Colors.green),
                        title: Text(isSent ? "Envoyé" : "Reçu"),
                        subtitle: Text(dateFormat.format(tx.date)),
                        trailing: Text(
                          "${isSent ? '-' : '+'}${tx.amount} FCFA",
                          style: TextStyle(fontWeight: FontWeight.bold, color: isSent ? Colors.red : Colors.green),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}