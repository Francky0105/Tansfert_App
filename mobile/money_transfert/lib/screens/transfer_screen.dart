import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  String? _errorMessage;
  bool _success = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _errorMessage = null;
      _success = false;
    });

    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();

    final ok = await wallet.transfer(
      token: auth.token!,
      recipient: _recipientController.text.trim(),
      amount: int.parse(_amountController.text.trim()),
    );

    if (ok) {
      setState(() => _success = true);
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      Navigator.of(context).pop();
    } else {
      setState(() => _errorMessage = wallet.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<WalletProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text("Transférer de l'argent")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _recipientController,
                  decoration: const InputDecoration(labelText: "Destinataire (email ou téléphone)", border: OutlineInputBorder()),
                  validator: (value) => (value == null || value.isEmpty) ? "Le destinataire est obligatoire" : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: "Montant (FCFA)", border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Le montant est obligatoire";
                    final amount = int.tryParse(value);
                    if (amount == null || amount <= 0) return "Montant invalide";
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                  ),
                if (_success)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text("Transfert réussi !", style: TextStyle(color: Colors.green), textAlign: TextAlign.center),
                  ),
                ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  child: isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text("Envoyer"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}