import 'package:ceiling_stare/domain/caffeine.dart';
import 'package:ceiling_stare/domain/presets.dart';
import 'package:ceiling_stare/ui/app_theme.dart';
import 'package:ceiling_stare/ui/copy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Every line with a voice, including each variant of the dynamic ones.
  final all = <String, String>{
    'stillActive': Copy.stillActive,
    'estimateNote': Copy.estimateNote(defaultHalfLife.inHours),
    'seeLog': Copy.seeLog,
    'tapToLog': Copy.tapToLog,
    'presetNote': Copy.presetNote,
    'otherSub': Copy.otherSub,
    'otherSheet': Copy.otherSheet,
    'rangeHint': Copy.rangeHint(maxDoseMg),
    'drinkCount 0': Copy.drinkCount(0),
    'drinkCount 1': Copy.drinkCount(1),
    'drinkCount 7': Copy.drinkCount(7),
    for (final (i, l) in Copy.loggedVariants(95).indexed) 'logged $i': l,
    'loggedAt': Copy.loggedAt(95, '05:07', yesterday: false),
    'loggedAt yesterday': Copy.loggedAt(95, '11:00 PM', yesterday: true),
    for (final (i, l) in Copy.removedVariants(95).indexed) 'removed $i': l,
    'pickerHelp': Copy.pickerHelp,
    'pickerCancel': Copy.pickerCancel,
    'pickerConfirm': Copy.pickerConfirm,
    'historyEmpty': Copy.historyEmpty,
    'themeIntro': Copy.themeIntro,
    'drawingNumber': Copy.drawingNumber,
    'drawingRevision': Copy.drawingRevision,
    'errorTitle': Copy.errorTitle,
    'errorBody': Copy.errorBody,
    for (final t in CsThemes.all) 'blurb ${t.id}': t.blurb,
  };

  group('house rules (docs/writing.md)', () {
    for (final e in all.entries) {
      test('${e.key} has no em or en dash, no exclamation mark', () {
        expect(e.value, isNot(matches(RegExp('[—–!]'))));
      });
      test('${e.key} is not empty and has no stray spaces at the ends', () {
        expect(e.value, isNotEmpty);
        expect(e.value, e.value.trim());
      });
    }
  });

  group('lines that carry a fact keep it', () {
    test(
      'the estimate note says it is an estimate and names the half-life',
      () {
        final note = Copy.estimateNote(5);
        expect(note.toLowerCase(), contains('estimate'));
        expect(note, contains('5 h'));
        expect(note, contains('half-life'));
      },
    );

    test('the preset note says the amounts are rough and points to Other', () {
      expect(Copy.presetNote.toLowerCase(), contains('ballpark'));
      expect(Copy.presetNote, contains('Other'));
    });

    test('the range hint states the actual limits', () {
      expect(Copy.rangeHint(1000), contains('1 to 1000'));
      expect(Copy.rangeHint(500), contains('1 to 500'));
    });

    test('feedback bars say what happened and how many milligrams', () {
      expect(Copy.logged(95), startsWith('Logged 95 mg'));
      expect(Copy.removed(63), startsWith('Removed 63 mg'));
      expect(Copy.loggedAt(95, '05:07', yesterday: false), contains('05:07'));
      expect(
        Copy.loggedAt(95, '11:00 PM', yesterday: true),
        allOf(contains('11:00 PM'), contains('yesterday')),
      );
    });

    test('the data error stays plain and says nothing was lost', () {
      expect(Copy.errorBody, contains('Nothing was changed or deleted'));
      expect(Copy.errorBody, contains('paused'));
      expect(Copy.errorTitle, contains("CAN'T READ"));
    });
  });

  group('no comment on how much caffeine is too much', () {
    // Going past the reference limit is a colour on the mug and nothing else.
    // These words would turn a joke into health advice.
    final forbidden = RegExp(
      r'\b(too much|overdose|unsafe|dangerous|health|should|stop|quit|cut back|limit)\b',
      caseSensitive: false,
    );
    for (final e in all.entries) {
      if (e.key == 'rangeHint') continue; // "limit" here is the input range
      test('${e.key} gives no health advice', () {
        expect(e.value, isNot(matches(forbidden)));
      });
    }
  });

  group('rotating lines', () {
    test('back-to-back logs get different lines', () {
      expect(Copy.logged(95, seed: 1), isNot(Copy.logged(95, seed: 2)));
      expect(Copy.removed(95, seed: 0), isNot(Copy.removed(95, seed: 1)));
    });

    test('the same seed gives the same line', () {
      expect(Copy.logged(95, seed: 3), Copy.logged(95, seed: 3));
    });

    test('any seed works, including large and repeating ones', () {
      final n = Copy.loggedVariants(95).length;
      expect(Copy.logged(95, seed: n), Copy.logged(95, seed: 0));
      expect(Copy.logged(95, seed: 10000), isNotEmpty);
      expect(Copy.removed(95, seed: 10000), isNotEmpty);
    });

    test('every variant starts with what happened and the milligrams', () {
      for (final l in Copy.loggedVariants(150)) {
        expect(l, startsWith('Logged 150 mg. '));
      }
      for (final r in Copy.removedVariants(150)) {
        expect(r, startsWith('Removed 150 mg. '));
      }
    });
  });

  test('drink count wording', () {
    expect(Copy.drinkCount(1), '1 drink');
    expect(Copy.drinkCount(2), '2 drinks');
    expect(Copy.drinkCount(0), isNot(contains('0')));
  });
}
