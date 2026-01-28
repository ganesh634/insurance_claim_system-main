import 'package:insurance_claim_system/models/claim_status.dart';
import 'package:insurance_claim_system/models/bill.dart';
import 'package:insurance_claim_system/models/financial_models.dart';

class Claim {
  final String id;
  final String patientName;
  final String policyNumber;
  final ClaimStatus status;
  final List<Bill> bills;
  final List<Advance> advances;
  final List<Settlement> settlements;
  final DateTime createdAt;

  Claim({
    required this.id,
    required this.patientName,
    required this.policyNumber,
    required this.status,
    required this.bills,
    required this.advances,
    required this.settlements,
    required this.createdAt,
  });

  double get totalBillAmount => bills.fold(0.0, (sum, bill) => sum + bill.amount);
  double get totalAdvances => advances.fold(0.0, (sum, adv) => sum + adv.amount);
  double get totalSettlements => settlements.fold(0.0, (sum, set) => sum + set.amount);
  double get pendingAmount => totalBillAmount - (totalAdvances + totalSettlements);

  Claim copyWith({
    String? patientName,
    String? policyNumber,
    ClaimStatus? status,
    List<Bill>? bills,
    List<Advance>? advances,
    List<Settlement>? settlements,
  }) {
    return Claim(
      id: id,
      patientName: patientName ?? this.patientName,
      policyNumber: policyNumber ?? this.policyNumber,
      status: status ?? this.status,
      bills: bills ?? this.bills,
      advances: advances ?? this.advances,
      settlements: settlements ?? this.settlements,
      createdAt: createdAt,
    );
  }
}
