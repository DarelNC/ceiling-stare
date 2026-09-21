/// Every line of the app that has a voice. The voice is dry and sarcastic: it
/// teases the habit and the app, never the user's health, and it never gets in
/// the way of a control. Plain control labels (MENU, BACK, UNDO, NOW, the time
/// chips, drink names) stay where they are used.
///
/// Rules (see docs/design.md, "Voice", and docs/writing.md):
/// - No em or en dashes, no exclamation marks.
/// - Lines that carry a fact keep the fact: the estimate note, the ballpark
///   note, the milligram range and the data error. `test/ui/copy_test.dart`
///   checks each still says it.
/// - Nothing here comments on how much caffeine is too much. Going past the
///   reference limit is a colour on the mug and nothing else.
abstract final class Copy {
  // Home

  static const stillActive = 'STILL IN YOU';

  /// The honesty caption under the big number. Must keep the word "estimate"
  /// and the half-life it is based on.
  static String estimateNote(int halfLifeHours) =>
      'an estimate. $halfLifeHours h half-life, no promises.';

  static const seeLog = 'THE DAMAGE';
  static const tapToLog = 'TAP TO CONFESS';

  /// Says the preset amounts are typical and points to Other for a real one.
  static const presetNote =
      'Ballpark numbers. Your cup is whatever size it is. '
      'Use Other for the real one.';

  static const otherSub = 'YOU TELL ME';
  static const otherSheet = 'SOMETHING ELSE';

  static String rangeHint(int max) =>
      'Whole milligrams, 1 to $max. Yes, there is a limit.';

  /// Today's drink count, on the home and history screens.
  static String drinkCount(int n) => switch (n) {
    0 => 'suspiciously clean',
    1 => '1 drink',
    _ => '$n drinks',
  };

  // Feedback bars

  static const _loggedTails = [
    'Judgment withheld.',
    'Noted. Quietly.',
    'Your secret is safe. It never leaves this phone.',
    'The mug remembers.',
    'Bold choice.',
  ];

  static const _removedTails = [
    'It never happened.',
    'Gone. We saw nothing.',
    'Erased. Convenient.',
  ];

  /// [seed] picks the tail, so back-to-back logs don't repeat the same joke.
  /// Callers pass how many doses were logged today.
  static String logged(int mg, {int seed = 0}) =>
      'Logged $mg mg. ${_loggedTails[seed % _loggedTails.length]}';

  /// Every variant of [logged], for tests that check the whole set.
  static List<String> loggedVariants(int mg) => [
    for (var i = 0; i < _loggedTails.length; i++) logged(mg, seed: i),
  ];

  static String loggedAt(int mg, String time, {required bool yesterday}) =>
      yesterday
      ? 'Logged $mg mg at $time yesterday. Night owl.'
      : 'Logged $mg mg at $time. If you say so.';

  static String removed(int mg, {int seed = 0}) =>
      'Removed $mg mg. ${_removedTails[seed % _removedTails.length]}';

  static List<String> removedVariants(int mg) => [
    for (var i = 0; i < _removedTails.length; i++) removed(mg, seed: i),
  ];

  // Time picker

  static const pickerHelp = 'WHEN DID YOU HAVE IT';
  static const pickerCancel = 'NEVER MIND';
  static const pickerConfirm = 'SET IT';

  // History and theme screens

  static const historyEmpty = 'Nothing logged. Either impressive or a lie.';

  static const themeIntro =
      'Pick a look. It sticks until you change your mind, which you will.';

  // Blueprint's drawing-office labels. They mean nothing.
  static const drawingNumber = 'DWG. CS-01';
  static const drawingRevision = 'REV. 3 A.M.';

  // Errors stay plain. A data problem is not the place for a joke.

  static const errorTitle = "CAN'T READ\nTHE SAVED LOG";
  static const errorBody =
      "Nothing was changed or deleted. Logging is paused so the stored data "
      "isn't overwritten.";
}
