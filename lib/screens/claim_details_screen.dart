import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:insurance_claim_system/providers/claim_provider.dart';
import 'package:insurance_claim_system/models/claim.dart';
import 'package:insurance_claim_system/models/claim_status.dart';

class ClaimDetailsScreen extends StatelessWidget {
  final String claimId;
  const ClaimDetailsScreen({super.key, required this.claimId});

  @override
  Widget build(BuildContext context) {
    final claimProvider = Provider.of<ClaimProvider>(context);
    final claim = claimProvider.claims.firstWhere((c) => c.id == claimId);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(claim.patientName),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bills', icon: Icon(Icons.receipt_long)),
              Tab(text: 'Advances', icon: Icon(Icons.payments)),
              Tab(text: 'Settlements', icon: Icon(Icons.check_circle)),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: Column(
          children: [
            _buildClaimHeader(context, claim),
            Expanded(
              child: TabBarView(
                children: [
                  _BillsList(claim: claim),
                  _AdvancesList(claim: claim),
                  _SettlementsList(claim: claim),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildActionToolbar(context, claim),
      ),
    );
  }

  Widget _buildClaimHeader(BuildContext context, Claim claim) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeaderItem(
                  label: 'Total Bill',
                  value: currencyFormat.format(claim.totalBillAmount),
                  color: Colors.blue),
              _HeaderItem(
                  label: 'Advances',
                  value: currencyFormat.format(claim.totalAdvances),
                  color: Colors.orange),
              _HeaderItem(
                  label: 'Settled',
                  value: currencyFormat.format(claim.totalSettlements),
                  color: Colors.green),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color:
                  claim.pendingAmount > 0 ? Colors.red[50] : Colors.green[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pending Amount',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  currencyFormat.format(claim.pendingAmount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: claim.pendingAmount > 0
                        ? Colors.red[900]
                        : Colors.green[900],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionToolbar(BuildContext context, Claim claim) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (claim.status == ClaimStatus.draft)
            ElevatedButton(
              onPressed: () =>
                  Provider.of<ClaimProvider>(context, listen: false)
                      .updateClaimStatus(claimId, ClaimStatus.submitted),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, foregroundColor: Colors.white),
              child: const Text('Submit Claim'),
            ),
          if (claim.status == ClaimStatus.submitted) ...[
            ElevatedButton(
              onPressed: () =>
                  Provider.of<ClaimProvider>(context, listen: false)
                      .updateClaimStatus(claimId, ClaimStatus.approved),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: const Text('Approve'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Provider.of<ClaimProvider>(context, listen: false)
                      .updateClaimStatus(claimId, ClaimStatus.rejected),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text('Reject'),
            ),
          ],
          if (claim.status == ClaimStatus.approved ||
              claim.status == ClaimStatus.partiallySettled)
            ElevatedButton(
              onPressed: () => _showAddDialog(context, 'Settlement'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              child: const Text('Add Settlement'),
            ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, String type) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type == 'Bill')
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              if (amount > 0) {
                final provider =
                    Provider.of<ClaimProvider>(context, listen: false);
                if (type == 'Bill') {
                  provider.addBill(claimId, titleController.text, amount);
                } else if (type == 'Advance') {
                  provider.addAdvance(claimId, amount);
                } else if (type == 'Settlement') {
                  provider.addSettlement(claimId, amount);
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _HeaderItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _HeaderItem(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _BillsList extends StatelessWidget {
  final Claim claim;
  const _BillsList({required this.claim});

  void _showAddDialog(BuildContext context, String type, String claimId) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type == 'Bill')
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              if (amount > 0) {
                final provider =
                    Provider.of<ClaimProvider>(context, listen: false);
                if (type == 'Bill')
                  provider.addBill(claimId, titleController.text, amount);
                else if (type == 'Advance')
                  provider.addAdvance(claimId, amount);
                else if (type == 'Settlement')
                  provider.addSettlement(claimId, amount);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    return Scaffold(
      body: claim.bills.isEmpty
          ? const Center(child: Text('No bills added'))
          : ListView.builder(
              itemCount: claim.bills.length,
              itemBuilder: (context, index) {
                final bill = claim.bills[index];
                return ListTile(
                  leading: const Icon(Icons.receipt_outlined),
                  title: Text(bill.title),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(bill.date)),
                  trailing: Text(currencyFormat.format(bill.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, 'Bill', claim.id),
        mini: true,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AdvancesList extends StatelessWidget {
  final Claim claim;
  const _AdvancesList({required this.claim});

  void _showAddDialog(BuildContext context, String type, String claimId) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type == 'Bill')
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              if (amount > 0) {
                final provider =
                    Provider.of<ClaimProvider>(context, listen: false);
                if (type == 'Bill')
                  provider.addBill(claimId, titleController.text, amount);
                else if (type == 'Advance')
                  provider.addAdvance(claimId, amount);
                else if (type == 'Settlement')
                  provider.addSettlement(claimId, amount);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    return Scaffold(
      body: claim.advances.isEmpty
          ? const Center(child: Text('No advances added'))
          : ListView.builder(
              itemCount: claim.advances.length,
              itemBuilder: (context, index) {
                final adv = claim.advances[index];
                return ListTile(
                  leading:
                      const Icon(Icons.payment_outlined, color: Colors.orange),
                  title: const Text('Advance Payment'),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(adv.date)),
                  trailing: Text(currencyFormat.format(adv.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, 'Advance', claim.id),
        mini: true,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SettlementsList extends StatelessWidget {
  final Claim claim;
  const _SettlementsList({required this.claim});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    return Scaffold(
      body: claim.settlements.isEmpty
          ? const Center(child: Text('No settlements recorded'))
          : ListView.builder(
              itemCount: claim.settlements.length,
              itemBuilder: (context, index) {
                final set = claim.settlements[index];
                return ListTile(
                  leading: const Icon(Icons.check_circle_outline,
                      color: Colors.green),
                  title: const Text('Final Settlement'),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(set.date)),
                  trailing: Text(currencyFormat.format(set.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
    );
  }
}

// Minor fix for the state access in the dialog
class _ClaimDetailsScreenState {}
