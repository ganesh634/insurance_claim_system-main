import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:insurance_claim_system/models/claim.dart';
import 'package:insurance_claim_system/models/claim_status.dart';
import 'package:insurance_claim_system/models/bill.dart';
import 'package:insurance_claim_system/models/financial_models.dart';

class ClaimProvider with ChangeNotifier {
  final List<Claim> _claims = [];
  final _uuid = const Uuid();

  ClaimProvider() {
    _addSampleData();
  }

  void _addSampleData() {
    final claim1Id = _uuid.v4();
    _claims.add(Claim(
      id: claim1Id,
      patientName: 'John Doe',
      policyNumber: 'POL-12345',
      status: ClaimStatus.submitted,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      bills: [
        Bill(id: _uuid.v4(), title: 'Hospital Room Charge', amount: 1500.0, date: DateTime.now().subtract(const Duration(days: 2))),
        Bill(id: _uuid.v4(), title: 'Surgery Fees', amount: 3500.0, date: DateTime.now().subtract(const Duration(days: 2))),
      ],
      advances: [
        Advance(id: _uuid.v4(), amount: 500.0, date: DateTime.now().subtract(const Duration(days: 2))),
      ],
      settlements: [],
    ));

    final claim2Id = _uuid.v4();
    _claims.add(Claim(
      id: claim2Id,
      patientName: 'Jane Smith',
      policyNumber: 'POL-98765',
      status: ClaimStatus.partiallySettled,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      bills: [
        Bill(id: _uuid.v4(), title: 'Consultation', amount: 200.0, date: DateTime.now().subtract(const Duration(days: 5))),
        Bill(id: _uuid.v4(), title: 'Laboratory Tests', amount: 800.0, date: DateTime.now().subtract(const Duration(days: 5))),
      ],
      advances: [],
      settlements: [
        Settlement(id: _uuid.v4(), amount: 400.0, date: DateTime.now().subtract(const Duration(days: 1))),
      ],
    ));
  }

  List<Claim> get claims => [..._claims];

  void addClaim(String patientName, String policyNumber) {
    final newClaim = Claim(
      id: _uuid.v4(),
      patientName: patientName,
      policyNumber: policyNumber,
      status: ClaimStatus.draft,
      bills: [],
      advances: [],
      settlements: [],
      createdAt: DateTime.now(),
    );
    _claims.add(newClaim);
    notifyListeners();
  }

  void updateClaimStatus(String claimId, ClaimStatus status) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index >= 0) {
      _claims[index] = _claims[index].copyWith(status: status);
      notifyListeners();
    }
  }

  void addBill(String claimId, String title, double amount) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index >= 0) {
      final bills = [..._claims[index].bills, Bill(id: _uuid.v4(), title: title, amount: amount, date: DateTime.now())];
      _claims[index] = _claims[index].copyWith(bills: bills);
      notifyListeners();
    }
  }

  void addAdvance(String claimId, double amount) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index >= 0) {
      final advances = [..._claims[index].advances, Advance(id: _uuid.v4(), amount: amount, date: DateTime.now())];
      _claims[index] = _claims[index].copyWith(advances: advances);
      notifyListeners();
    }
  }

  void addSettlement(String claimId, double amount) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index >= 0) {
      final settlements = [..._claims[index].settlements, Settlement(id: _uuid.v4(), amount: amount, date: DateTime.now())];
      
      var newStatus = _claims[index].status;
      // Logical transition: if settled and pending is 0, maybe approved/closed? 
      // But the requirements say "Partially Settled" is a status.
      if (amount > 0) {
        newStatus = ClaimStatus.partiallySettled;
      }

      _claims[index] = _claims[index].copyWith(settlements: settlements, status: newStatus);
      notifyListeners();
    }
  }

  void removeBill(String claimId, String billId) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index >= 0) {
      final bills = _claims[index].bills.where((b) => b.id != billId).toList();
      _claims[index] = _claims[index].copyWith(bills: bills);
      notifyListeners();
    }
  }
}
