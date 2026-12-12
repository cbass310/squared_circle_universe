import 'package:isar/isar.dart';

part 'financial_record.g.dart';

@collection
class FinancialRecord {
  Id id = Isar.autoIncrement;
  
  late int year;
  late int week;
  
  // Income Buckets
  late int tvRevenue;
  late int ticketSales;
  late int merchandiseSales;
  late int sponsorshipRevenue;
  late int ppvRevenue;
  // v1.1 Nullable Income Buckets (backward-compatible with v1.0 saves)
  int? sponsorUpfrontIncome;
  int? eventIncome;

  // Expense Buckets
  late int rosterPayroll;
  late int productionCosts;
  late int facilityCosts;
  late int logisticsCosts;
  // v1.1 Nullable Expense Buckets (backward-compatible with v1.0 saves)
  int? trainingAndScoutingCosts;
  int? talentBonusAndBuyoutCosts;
  int? capitalExpenditures;
  int? eventExpenses;

  // Computed Properties (Ignored by Isar, used by UI)
  @ignore
  int get totalIncome =>
      tvRevenue +
      ticketSales +
      merchandiseSales +
      sponsorshipRevenue +
      ppvRevenue +
      (sponsorUpfrontIncome ?? 0) +
      (eventIncome ?? 0);

  @ignore
  int get totalExpense =>
      rosterPayroll +
      productionCosts +
      facilityCosts +
      logisticsCosts +
      (trainingAndScoutingCosts ?? 0) +
      (talentBonusAndBuyoutCosts ?? 0) +
      (capitalExpenditures ?? 0) +
      (eventExpenses ?? 0);

  @ignore
  int get netProfit => totalIncome - totalExpense;
}