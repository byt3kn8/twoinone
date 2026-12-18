import 'tables.dart';

/// Starting values for the New batch form. The owner can change every one
/// of them, and what they choose is saved on the batch, so these are only
/// first guesses, not rules.
///
/// WORKING ASSUMPTIONS. Replace with real numbers:
/// - prices: quotes from 2 local buyers (Orem's rule: middle value +/- KES 50)
/// - deaths alert: the vet sets it
abstract final class BatchDefaults {
  static const currency = 'KES';
  static const priceUnit = PriceUnit.perKg;

  /// Live broilers are mostly quoted per kg. KES 400/kg is the middle of
  /// the 350 to 450 band from the Dec 2026 price research.
  static const targetPerKgKes = 400;

  /// About a 2 kg bird at KES 400/kg.
  static const targetPerBirdKes = 800;

  /// PLACEHOLDER until the vet sets it.
  static const alertDeathsDay = 3;

  static int targetKes(PriceUnit unit) => switch (unit) {
    PriceUnit.perKg => targetPerKgKes,
    PriceUnit.perBird => targetPerBirdKes,
  };
}

/// Money is saved as whole cents. The form takes whole shillings.
int kesToCents(int kes) => kes * 100;
