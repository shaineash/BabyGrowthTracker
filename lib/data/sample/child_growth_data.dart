import 'package:flutter/material.dart';

/// Child growth and milestone content for the "My Child" page (after birth).
///
/// Weights and heights are approximate medians and normal ranges from the
/// WHO Child Growth Standards (0–5 years) and WHO Growth Reference (5–19
/// years). Milestones follow the CDC "Learn the Signs. Act Early." checklists
/// (2022). Values are guides only — the pediatrician's growth chart is the
/// most accurate.

class ChildAgeStage {
  const ChildAgeStage({
    required this.label,
    required this.months,
    required this.icon,
    required this.boy,
    required this.girl,
    required this.milestones,
    required this.notice,
    required this.askDoctor,
  });

  final String label;
  final int months;
  final IconData icon;

  /// (weight kg, height/length cm) medians.
  final (double, double) boy;
  final (double, double) girl;

  /// Things most children can do by this age (CDC).
  final List<String> milestones;

  /// Other things you may notice at this age.
  final List<String> notice;

  /// Talk to the pediatrician if…
  final List<String> askDoctor;

  (double, double) median(String sex) => sex == 'girl' ? girl : boy;

  /// Approximate normal range (about the 3rd–97th percentile).
  String weightRange(String sex) {
    final w = median(sex).$1;
    final lo = months == 0 ? w * 0.76 : w * 0.80;
    final hi = months == 0 ? w * 1.30 : w * 1.22;
    return '${lo.toStringAsFixed(1)}–${hi.toStringAsFixed(1)} kg';
  }

  String heightRange(String sex) {
    final h = median(sex).$2;
    return '${(h * 0.94).toStringAsFixed(0)}–${(h * 1.06).toStringAsFixed(0)} cm';
  }
}

const childAgeStages = <ChildAgeStage>[
  ChildAgeStage(
    label: 'Newborn', months: 0, icon: Icons.child_friendly_rounded,
    boy: (3.3, 49.9), girl: (3.2, 49.1),
    milestones: [
      'Turns toward your voice and familiar sounds',
      'Has strong reflexes: sucking, rooting and grasping',
      'Sees faces best at 20–30 cm away',
    ],
    notice: [
      'Sleeps 14–17 hours a day in short stretches',
      'Feeds 8–12 times in 24 hours',
      'May lose up to 10% of birth weight in the first days, then regains it by about 2 weeks',
    ],
    askDoctor: ['Not feeding well or very sleepy', 'Yellow skin spreading to the belly or legs', 'Fever of 38°C or higher'],
  ),
  ChildAgeStage(
    label: '1 month', months: 1, icon: Icons.child_care_rounded,
    boy: (4.5, 54.7), girl: (4.2, 53.7),
    milestones: [
      'Lifts head briefly during tummy time',
      'Looks at your face and follows it a little',
      'Calms down when picked up or spoken to',
    ],
    notice: ['Gains about 150–200 g a week', 'Starts to have longer awake times', 'Cries more around 6 weeks — this is normal and peaks then improves'],
    askDoctor: ['Does not respond to loud sounds', 'Feeds poorly or has fewer than 6 wet diapers a day'],
  ),
  ChildAgeStage(
    label: '2 months', months: 2, icon: Icons.sentiment_satisfied_alt_rounded,
    boy: (5.6, 58.4), girl: (5.1, 57.1),
    milestones: [
      'Smiles when you talk to or smile at them',
      'Holds head up during tummy time',
      'Looks at you, makes sounds other than crying',
      'Moves both arms and both legs',
    ],
    notice: ['Starts cooing', 'Opens hands briefly', 'Due for the 6-week (or 2-month) vaccines'],
    askDoctor: ['Does not smile at people', 'Does not watch things as they move'],
  ),
  ChildAgeStage(
    label: '4 months', months: 4, icon: Icons.toys_rounded,
    boy: (7.0, 63.9), girl: (6.4, 62.1),
    milestones: [
      'Holds head steady without support when held',
      'Pushes up onto elbows during tummy time',
      'Makes sounds back when you talk; laughs',
      'Brings hands to mouth; holds a toy',
    ],
    notice: ['Weight is usually about double the birth weight around 4–5 months', 'Drooling and chewing on hands'],
    askDoctor: ['Cannot hold head steady', 'Does not bring things to mouth or make sounds'],
  ),
  ChildAgeStage(
    label: '6 months', months: 6, icon: Icons.restaurant_rounded,
    boy: (7.9, 67.6), girl: (7.3, 65.7),
    milestones: [
      'Rolls from tummy to back',
      'Leans on hands to support self when sitting',
      'Knows familiar people; laughs',
      'Takes turns making sounds with you',
    ],
    notice: ['Ready to start solid foods with continued breastfeeding (WHO)', 'First teeth may appear (usually 6–10 months)'],
    askDoctor: ['Does not reach for things', 'Seems very stiff or very floppy'],
  ),
  ChildAgeStage(
    label: '9 months', months: 9, icon: Icons.crib_rounded,
    boy: (8.9, 72.0), girl: (8.2, 70.1),
    milestones: [
      'Sits without support',
      'Gets to a sitting position by self',
      'Is shy, clingy or fearful around strangers',
      'Makes sounds like "mamamama" and "babababa"',
      'Looks for objects when dropped out of sight',
    ],
    notice: ['Crawls or scoots', 'Picks up small food with thumb and fingers'],
    askDoctor: ['Does not bear weight on legs with support', 'Does not respond to own name'],
  ),
  ChildAgeStage(
    label: '1 year', months: 12, icon: Icons.cake_rounded,
    boy: (9.6, 75.7), girl: (8.9, 74.0),
    milestones: [
      'Pulls up to stand; walks holding furniture',
      'Waves "bye-bye"',
      'Calls a parent "mama" or "dada" or another special name',
      'Plays games like pat-a-cake',
    ],
    notice: ['Birth weight is usually about tripled', 'Eats family foods cut small; can start drinking from a cup'],
    askDoctor: ['Does not point or wave', 'Loses skills they once had'],
  ),
  ChildAgeStage(
    label: '15 months', months: 15, icon: Icons.directions_walk_rounded,
    boy: (10.3, 79.1), girl: (9.6, 77.5),
    milestones: [
      'Takes a few steps on own',
      'Tries to say one or two words besides "mama" or "dada"',
      'Copies other children while playing',
      'Points to ask for something',
    ],
    notice: ['Growth slows down compared to the first year', 'Appetite may become smaller and picky'],
    askDoctor: ['Is not walking', 'Does not know familiar names for people or things'],
  ),
  ChildAgeStage(
    label: '18 months', months: 18, icon: Icons.record_voice_over_rounded,
    boy: (10.9, 82.3), girl: (10.2, 80.7),
    milestones: [
      'Walks without holding on',
      'Tries to say three or more words besides "mama" or "dada"',
      'Points to show you something interesting',
      'Tries to use a spoon; drinks from a cup',
    ],
    notice: ['Tantrums start as they want more independence', 'Likes to help with simple chores'],
    askDoctor: ['Does not point to show things', 'Does not have at least 6 words'],
  ),
  ChildAgeStage(
    label: '2 years', months: 24, icon: Icons.sports_soccer_rounded,
    boy: (12.2, 87.1), girl: (11.5, 85.7),
    milestones: [
      'Kicks a ball; runs',
      'Says at least two words together, like "more milk"',
      'Points to things in a book when you ask',
      'Notices when others are hurt or upset',
    ],
    notice: ['Height at 2 years is about half of adult height', 'Starts pretend play'],
    askDoctor: ['Does not use 2-word phrases', 'Does not copy actions or words'],
  ),
  ChildAgeStage(
    label: '2½ years', months: 30, icon: Icons.extension_rounded,
    boy: (13.3, 91.9), girl: (12.7, 90.7),
    milestones: [
      'Says about 50 words',
      'Takes some clothes off by self',
      'Jumps off the ground with both feet',
      'Plays next to and sometimes with other children',
    ],
    notice: ['May be ready to start toilet training (usually 18 months–3 years)', 'Names items in a picture book'],
    askDoctor: ['Speech is very hard to understand by family', 'Does not play pretend'],
  ),
  ChildAgeStage(
    label: '3 years', months: 36, icon: Icons.pedal_bike_rounded,
    boy: (14.3, 96.1), girl: (13.9, 95.1),
    milestones: [
      'Talks in short conversations (2–3 back-and-forth exchanges)',
      'Asks "who," "what," "where" or "why" questions',
      'Draws a circle when shown how',
      'Calms down within 10 minutes after you leave',
    ],
    notice: ['Gains about 2 kg and 6–8 cm a year', 'Ready for preschool-style play and simple rules'],
    askDoctor: ['Falls down a lot or has trouble with stairs', 'Does not speak in sentences'],
  ),
  ChildAgeStage(
    label: '4 years', months: 48, icon: Icons.palette_rounded,
    boy: (16.3, 103.3), girl: (16.1, 102.7),
    milestones: [
      'Says sentences with four or more words',
      'Names a few colors',
      'Catches a large ball most of the time',
      'Comforts others who are hurt or sad',
    ],
    notice: ['Pretend play becomes more creative', 'Can usually use the toilet during the day'],
    askDoctor: ['Cannot jump in place', 'Ignores other children'],
  ),
  ChildAgeStage(
    label: '5 years', months: 60, icon: Icons.school_rounded,
    boy: (18.3, 110.0), girl: (18.2, 109.4),
    milestones: [
      'Tells a story with at least two events',
      'Counts to 10',
      'Hops on one foot',
      'Buttons some buttons',
      'Follows rules and takes turns in games',
    ],
    notice: ['Ready for kindergarten', 'First baby teeth may become loose (about 5–7 years)'],
    askDoctor: ['Is very fearful, shy or aggressive', 'Cannot tell first and last name'],
  ),
  ChildAgeStage(
    label: '6 years', months: 72, icon: Icons.menu_book_rounded,
    boy: (20.5, 116.0), girl: (20.2, 115.1),
    milestones: [
      'Reads and writes some simple words',
      'Can tie shoes or is learning to',
      'Understands right and wrong and simple rules',
      'Plays well in groups and makes friends',
    ],
    notice: ['Grows about 5–6 cm a year', 'Needs 9–12 hours of sleep'],
    askDoctor: ['Has trouble following simple instructions', 'Has big problems with friends or school'],
  ),
];

/// Index of the stage closest to (and not older than) [months].
int stageForMonths(int months) {
  var idx = 0;
  for (var i = 0; i < childAgeStages.length; i++) {
    if (childAgeStages[i].months <= months) idx = i;
  }
  return idx;
}

// =============================================================== BMI

/// WHO BMI-for-age medians (kg/m²) by age in months.
const _bmiMedian = {
  'boy': [(0, 13.4), (1, 14.9), (2, 16.3), (3, 16.9), (4, 17.2), (6, 17.3), (9, 17.2), (12, 16.8), (18, 16.4), (24, 16.0), (36, 15.6), (48, 15.3), (60, 15.2), (72, 15.3)],
  'girl': [(0, 13.3), (1, 14.6), (2, 15.8), (3, 16.4), (4, 16.7), (6, 16.9), (9, 16.7), (12, 16.4), (18, 16.0), (24, 15.7), (36, 15.4), (48, 15.3), (60, 15.3), (72, 15.3)],
};

double _medianFor(String sex, int months) {
  final table = _bmiMedian[sex == 'girl' ? 'girl' : 'boy']!;
  if (months <= table.first.$1) return table.first.$2;
  for (var i = 1; i < table.length; i++) {
    final (m1, v1) = table[i - 1];
    final (m2, v2) = table[i];
    if (months <= m2) return v1 + (v2 - v1) * (months - m1) / (m2 - m1);
  }
  return table.last.$2;
}

enum BmiLevel { underweight, healthy, overweight, obesity }

class BmiResult {
  const BmiResult(this.bmi, this.level, this.explanation);
  final double bmi;
  final BmiLevel level;
  final String explanation;
}

/// Child BMI category using WHO BMI-for-age (approximate z-score).
/// Under 5: underweight < −2 SD, overweight > +2 SD, obesity > +3 SD.
/// 5 years and up: overweight > +1 SD, obesity > +2 SD.
BmiResult childBmi({required double bmi, required int months, required String sex}) {
  final med = _medianFor(sex, months);
  // WHO BMI distributions are skewed: about 1.2 below and 1.4 above the median.
  final z = bmi < med ? (bmi - med) / 1.2 : (bmi - med) / 1.4;
  final under5 = months < 60;
  final BmiLevel level;
  if (z < -2) {
    level = BmiLevel.underweight;
  } else if (under5 ? z > 3 : z > 2) {
    level = BmiLevel.obesity;
  } else if (under5 ? z > 2 : z > 1) {
    level = BmiLevel.overweight;
  } else {
    level = BmiLevel.healthy;
  }
  return BmiResult(bmi, level,
      'Typical BMI for this age is about ${med.toStringAsFixed(1)}. Children are compared with other children of the same age and sex, not with adult BMI numbers.');
}

/// Adult BMI category (for Mom or Dad).
BmiResult adultBmi(double bmi) {
  final level = bmi < 18.5
      ? BmiLevel.underweight
      : bmi < 25
          ? BmiLevel.healthy
          : bmi < 30
              ? BmiLevel.overweight
              : BmiLevel.obesity;
  return BmiResult(bmi, level, 'Adult BMI = weight (kg) ÷ height (m)².');
}

class BmiInfo {
  const BmiInfo(this.label, this.color, this.bg, this.icon, this.face, this.childText, this.adultText);
  final String label;
  final Color color;
  final Color bg;
  final IconData icon;
  final String face;
  final String childText;
  final String adultText;
}

const bmiInfo = {
  BmiLevel.healthy: BmiInfo(
    'Healthy weight', Color(0xFF2E7D32), Color(0xFFE3F2E5), Icons.sentiment_very_satisfied_rounded, 'Very happy',
    'Within the normal range for age and sex. Keep up balanced meals, play and sleep.',
    'BMI of 18.5 to 24.9 (for Asian adults, risk can start higher around a BMI of 23).',
  ),
  BmiLevel.underweight: BmiInfo(
    'Underweight', Color(0xFF9A7300), Color(0xFFFFF4CC), Icons.sentiment_satisfied_rounded, 'Happy',
    'Lower than most children of the same age. It can point to not getting enough nutrients or an illness — check with the pediatrician.',
    'BMI below 18.5 for most adults (can point to not getting enough nutrients or an underlying health issue).',
  ),
  BmiLevel.overweight: BmiInfo(
    'Overweight', Color(0xFFC25E00), Color(0xFFFFE6CF), Icons.sentiment_dissatisfied_rounded, 'Sad',
    'Higher than most children of the same age. Focus on active play, water instead of sweet drinks, and family meals.',
    'BMI of 25.0 to 29.9 (can raise risk for heart disease, type 2 diabetes, or joint strain).',
  ),
  BmiLevel.obesity: BmiInfo(
    'Obesity', Color(0xFFC62828), Color(0xFFFDE3E3), Icons.sentiment_very_dissatisfied_rounded, 'Very sad',
    'Much higher than most children of the same age. Please talk with the pediatrician for a healthy plan.',
    'BMI of 30.0 or higher.',
  ),
};

/// Display order for the legend.
const bmiLegendOrder = [BmiLevel.underweight, BmiLevel.healthy, BmiLevel.overweight, BmiLevel.obesity];