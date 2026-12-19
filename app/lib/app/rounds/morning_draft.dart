import '../../data/database.dart';
import '../../data/repos/round_repo.dart';
import '../../data/tables.dart';

/// Kilograms in one bag of broiler feed. PLACEHOLDER: 50 kg is the usual
/// bag in Kenya, but check the bags your supplier actually sells.
const double kFeedBagKg = 50;

/// The feed choices on step 3, in bags.
const feedBagChoices = [0.0, 0.5, 1.0, 1.5, 2.0];

/// Template keys that have their own step. Every other morning item goes on
/// step 4 (feed, water, comfort), including items the owner adds later.
const _gearKey = 'checkGear';
const _footbathKey = 'checkFootbath';
const _deadKey = 'checkDeadCount';
const _sickKey = 'checkSickCount';
const _ownStep = {_gearKey, _footbathKey, _deadKey, _sickKey};

/// Writes bags the way people say them: 1.5 -> "1½".
String bagsLabel(double bags) {
  final whole = bags.floor();
  final half = bags - whole >= 0.5;
  if (!half) return '$whole';
  return whole == 0 ? '½' : '$whole½';
}

/// Everything the worker has entered so far in one morning round.
///
/// It lives in memory only, while the screens are open. Nothing is saved
/// until the summary's Save button calls [toChecks] and [toEvents].
///
/// Note what is NOT here: the "are you well?" answer. The screen keeps it
/// in a local variable and drops it, so it can never reach the database.
class MorningDraft {
  MorningDraft(List<ChecklistItem> items) : items = [...items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// The active morning items, in sortOrder.
  final List<ChecklistItem> items;

  int dead = 0;
  int sick = 0;
  double feedBags = 0;
  String note = '';

  /// Ticks, numbers and text answers, by template item id.
  final Map<String, String> _answers = {};

  ChecklistItem? _byKey(String key) => items.where((i) => i.label == key).firstOrNull;

  ChecklistItem? get gearItem => _byKey(_gearKey);
  ChecklistItem? get footbathItem => _byKey(_footbathKey);

  /// Step 4 items: everything without its own step.
  List<ChecklistItem> get comfortItems => items.where((i) => !_ownStep.contains(i.label)).toList();

  bool isTicked(ChecklistItem item) => _answers[item.id] == 'yes';
  void setTicked(ChecklistItem item, bool on) => _answers[item.id] = on ? 'yes' : 'no';

  String textAnswer(ChecklistItem item) => _answers[item.id] ?? '';
  void setText(ChecklistItem item, String value) => _answers[item.id] = value;

  /// Gear has to be on before going in. If the owner removed the item,
  /// there is nothing to tick.
  bool get gearDone => gearItem == null || isTicked(gearItem!);
  bool get footbathDone => footbathItem == null || isTicked(footbathItem!);

  double get feedKg => feedBags * kFeedBagKg;

  /// The answer to show and save for [item].
  String? answerFor(ChecklistItem item) {
    if (item.label == _deadKey) return '$dead';
    if (item.label == _sickKey) return '$sick';
    return switch (item.answerType) {
      AnswerType.tick => isTicked(item) ? 'yes' : 'no',
      AnswerType.number || AnswerType.text => _clean(_answers[item.id]),
    };
  }

  /// One answer per item, so an unticked box is saved as "no", not skipped.
  List<CheckAnswer> toChecks() => [for (final i in items) CheckAnswer(i.id, answer: answerFor(i))];

  /// Deaths, sick birds and feed, for the charts. Zero is not an event:
  /// the round_check rows already say "0 dead today".
  List<RoundEvent> toEvents() => [
    if (dead > 0) RoundEvent(EventType.death, dead.toDouble()),
    if (sick > 0) RoundEvent(EventType.sick, sick.toDouble()),
    if (feedBags > 0) RoundEvent(EventType.feedUsed, feedKg, unit: 'kg'),
  ];

  String? get cleanNote => _clean(note);

  static String? _clean(String? s) {
    final t = s?.trim() ?? '';
    // The text fields stop typing at the column limits (120 / 280).
    return t.isEmpty ? null : t;
  }
}
