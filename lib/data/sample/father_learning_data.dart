import '../models/content_models.dart';
import 'pregnancy_data.dart';
import 'wellness_data.dart';

/// Father's Learning Guide content, based on public guidance from WHO, CDC,
/// ACOG, the American Academy of Pediatrics (AAP), NHS, UNICEF and the
/// Philippine DOH. General education only.

const _commonSources = [
  'WHO — Pregnancy and newborn care recommendations',
  'CDC — Pregnancy; Positive parenting tips',
  'ACOG — Partner support during pregnancy',
];

/// Understanding Pregnancy: the current week and the next weeks.
GuideTopic understandingPregnancy(int week) {
  final w = week.clamp(1, 40);
  final now = weekInfo(w);
  final upcoming = [for (var i = w + 1; i <= (w + 4).clamp(1, 40); i++) weekInfo(i)];
  final tri = trimesterOf(w);

  return GuideTopic(
    id: 'learn-understanding',
    title: 'Understanding Pregnancy',
    subtitle: 'Week $w · ${trimesterName(tri)}',
    intro:
        'Knowing what is happening to Mom and the baby each week helps you understand her feelings and give the right help at the right time.',
    sections: [
      GuideSection('This week (week $w) — baby', [
        'Size: ${now.size.toLowerCase()}${now.measurements.isEmpty ? '' : ' (${now.measurements})'}.',
        now.baby,
      ]),
      GuideSection('This week — Mom', [now.mom, now.tip], tone: GuideTone.doThis),
      if (upcoming.isNotEmpty)
        GuideSection('Coming up in the next weeks', [
          for (final u in upcoming) 'Week ${u.week} (≈ ${u.fruit}): ${u.baby}',
        ]),
      GuideSection('How you can help now', dadHelpForWeek(w), tone: GuideTone.doThis),
      const GuideSection('The three trimesters', [
        'First (weeks 1–13): organs form; Mom may have nausea, tiredness and mood swings.',
        'Second (weeks 14–27): energy often returns, the bump shows and baby starts kicking.',
        'Third (weeks 28–40): baby gains weight; Mom has less sleep, more discomfort and more checkups.',
      ]),
      const GuideSection('Warning signs — bring Mom to the hospital', [
        'Vaginal bleeding or leaking fluid.',
        'Severe headache, blurred vision or sudden swelling of the face and hands.',
        'Strong belly pain, or regular contractions before 37 weeks.',
        'Fever, or the baby moving much less than usual.',
      ], tone: GuideTone.warning),
    ],
    sources: const [..._commonSources, 'NHS — Your pregnancy week by week'],
  );
}

const supportingMomTopic = GuideTopic(
  id: 'learn-support',
  title: 'Supporting Mom',
  subtitle: 'Emotional, physical and practical support',
  intro:
      'Studies show that when partners are involved, mothers have less stress, attend more checkups and recover better after birth. You do not need to be perfect — you need to be present.',
  sections: [
    GuideSection('Emotional support', [
      'Ask every day: "How are you feeling?" and listen without fixing or judging.',
      'Tell her she is doing a great job — encouragement matters.',
      'Be patient with mood swings; they are often caused by hormones and tiredness.',
      'Spend quality time together without phones.',
    ], tone: GuideTone.doThis),
    GuideSection('Physical and practical support', [
      'Take over chores that involve heavy lifting, strong chemicals or cat litter.',
      'Cook or prepare healthy meals and keep water and snacks within her reach.',
      'Give back or foot massages (gently) and help her rest.',
      'Go with her to prenatal checkups and ultrasounds.',
      'Remind her to take her vitamins.',
    ], tone: GuideTone.doThis),
    GuideSection('Avoid', [
      'Smoking or vaping near her or inside the home.',
      'Criticizing her body, eating or emotions.',
      'Leaving all baby decisions and chores to her.',
      'Ignoring signs of sadness or anxiety.',
    ], tone: GuideTone.avoid),
    GuideSection('Watch for signs she needs more help', [
      'Sad, hopeless or anxious most of the day for more than 2 weeks.',
      'No interest in things she used to enjoy, or not sleeping even when she can.',
      'Talk of harming herself or the baby — get help right away (NCMH crisis hotline 1553, or 911).',
    ], tone: GuideTone.warning),
  ],
  sources: [..._commonSources, 'ACOG — Perinatal depression'],
);

const preparingForBabyTopic = GuideTopic(
  id: 'learn-preparing',
  title: 'Preparing for Baby',
  subtitle: 'Home, hospital, documents and money',
  intro:
      'Getting ready early lowers stress before the due date. Aim to have the essentials ready by about 36 weeks, because babies can come early.',
  sections: [
    GuideSection('Safe home', [
      'Prepare a crib or bassinet with a firm, flat mattress and a fitted sheet only.',
      'Keep the home smoke-free.',
      'Check that fans, outlets and sharp objects are safe and out of reach.',
      'Wash baby clothes and sheets with mild, fragrance-free detergent.',
    ], tone: GuideTone.doThis),
    GuideSection('Hospital bag (ready by 36 weeks)', [
      'Mom: Mother and Child Book/prenatal records, valid IDs, PhilHealth papers, clothes, nursing bra, maternity pads, toiletries.',
      'Baby: going-home clothes, cap, mittens, socks, diapers, wipes, receiving blanket.',
      'Dad: phone and charger, cash, snacks, water, change of clothes.',
    ], tone: GuideTone.product),
    GuideSection('Plans to make together', [
      'Which hospital or birthing center, and the fastest route there (day and night).',
      'Who will drive, and a backup driver.',
      'Who will look after the home or other children.',
      'Your leave from work — check your paternity leave benefits.',
    ], tone: GuideTone.doThis),
    GuideSection('Money and documents', [
      'Make a simple budget for checkups, delivery, and the first months (diapers, milk if needed, vaccines).',
      'Check PhilHealth membership and maternity benefits early.',
      'Start an emergency fund — even small weekly savings help.',
      'Know what you need for the birth certificate registration.',
    ], tone: GuideTone.info),
    GuideSection('Avoid', [
      'Pillows, bumpers, blankets and stuffed toys in the crib.',
      'Buying everything at once — get essentials first and add later.',
      'Second-hand car seats or cribs that are damaged or recalled.',
    ], tone: GuideTone.avoid),
  ],
  sources: [..._commonSources, 'AAP — Safe sleep recommendations', 'PhilHealth — Maternity care package'],
);

const newbornCareTopic = GuideTopic(
  id: 'learn-newborn',
  title: 'Newborn Care',
  subtitle: 'What to learn and what to avoid',
  intro:
      'The first weeks with a newborn are about feeding, sleeping, diapers and lots of comfort. Learning these skills before birth makes you a confident partner.',
  sections: [
    GuideSection('Learn these skills', [
      'Holding: always support the head and neck.',
      'Diapers: change 8–10 times a day; wipe front to back.',
      'Burping: hold baby upright on your shoulder and pat gently.',
      'Bathing: sponge baths until the cord stump falls off (about 1–2 weeks).',
      'Cord care: keep the stump clean and dry; fold the diaper below it.',
      'Swaddling and soothing: gentle rocking, shushing and skin-to-skin contact.',
    ], tone: GuideTone.doThis),
    GuideSection('Feeding', [
      'WHO recommends breastfeeding only (no water or other food) for the first 6 months.',
      'Newborns feed 8–12 times in 24 hours.',
      'Support Mom: bring water and snacks, take over burping and diaper changes.',
      'If using formula, prepare it exactly as the label says with safe, boiled water.',
    ]),
    GuideSection('Safe sleep', [
      'Always place baby on the back to sleep.',
      'Share a room, not a bed, for at least the first 6 months.',
      'Keep the crib empty — no pillows, blankets or toys.',
    ], tone: GuideTone.doThis),
    GuideSection('Avoid', [
      'Never shake a baby — if you feel frustrated, put baby safely in the crib and step away for a few minutes.',
      'Do not give water, honey, or herbal drinks to babies under 6 months (honey: under 1 year).',
      'Do not put anything in baby\'s ears or nose.',
      'Do not smoke near the baby or on clothes you wear when holding baby.',
      'Do not leave baby alone on a bed, sofa or changing table.',
      'Avoid kissing the baby\'s face if you are sick; wash hands before holding.',
    ], tone: GuideTone.avoid),
    GuideSection('Get medical help right away if', [
      'Fever of 38°C or higher in a baby under 3 months.',
      'Trouble breathing, bluish lips, or very floppy body.',
      'Yellow skin that spreads to the belly or legs.',
      'Not feeding well, fewer wet diapers, or nonstop crying.',
      'Redness, pus or a bad smell around the cord.',
    ], tone: GuideTone.warning),
    GuideSection('Vaccines', [
      'BCG and Hepatitis B are given at birth.',
      'Follow the DOH immunization schedule and keep the baby book updated.',
    ], tone: GuideTone.product),
  ],
  sources: [
    'WHO — Newborn care and breastfeeding',
    'AAP — HealthyChildren.org newborn care',
    'DOH Philippines — Essential Intrapartum and Newborn Care; National Immunization Program',
  ],
);

const childDevelopmentTopic = GuideTopic(
  id: 'learn-development',
  title: 'Child Development',
  subtitle: 'How Dad helps a child grow (0–6 years)',
  intro:
      'Children learn through play, talk and loving routines. Fathers who play, read and care every day help children develop language, confidence and self-control.',
  sections: [
    GuideSection('Infancy (0–12 months)', [
      'Talk, sing and make faces — babies learn language from your voice.',
      'Give tummy time every day while awake and watched.',
      'Respond quickly to crying; it builds trust.',
      'Start iron-rich, mashed foods at 6 months while continuing breastfeeding.',
    ]),
    GuideSection('Toddlerhood (1–3 years)', [
      'Read picture books together every day.',
      'Let them try things on their own (feeding, dressing) and praise effort.',
      'Keep routines for meals, naps and bedtime.',
      'Limit screen time: none under 18–24 months except video calls.',
    ]),
    GuideSection('Early childhood (3–6 years)', [
      'Play pretend, build blocks, draw and count together.',
      'Teach feelings words: "You look angry. Let\'s breathe together."',
      'Give simple chores like putting toys away.',
      'Screen time: no more than 1 hour a day of good-quality content, watched together.',
    ]),
    GuideSection('Avoid', [
      'Spanking, shouting or shaming — they increase fear and behavior problems.',
      'Comparing your child to other children.',
      'Using phones or TV to keep the child quiet for long periods.',
    ], tone: GuideTone.avoid),
    GuideSection('Talk to the pediatrician if your child', [
      'Does not smile at people by about 2 months, or does not babble by about 9 months.',
      'Does not walk by about 18 months or say single words by about 15–18 months.',
      'Loses skills they used to have.',
    ], tone: GuideTone.warning),
  ],
  sources: ['CDC — Learn the Signs. Act Early.', 'AAP — Media use guidelines', 'UNICEF — Early childhood development'],
);

const responsibleFatherhoodTopic = GuideTopic(
  id: 'learn-fatherhood',
  title: 'Responsible Fatherhood',
  subtitle: 'Mind, body, habits, hygiene and savings',
  intro:
      'A healthy, steady father is one of the best gifts for a child. Taking care of yourself is not selfish — it helps you take care of your family.',
  sections: [
    GuideSection('Mental health', [
      'Up to 1 in 10 new fathers experience depression — it is common and treatable.',
      'Talk about stress with your partner, a friend or a counselor.',
      'Sleep when you can; share night duties in shifts.',
      'Signs to get help: anger, withdrawal, drinking more, or feeling hopeless for 2 weeks or more. NCMH hotline: 1553.',
    ], tone: GuideTone.doThis),
    GuideSection('Physical health', [
      'Get a yearly checkup and keep your vaccines up to date (flu, Tdap if you will hold the baby).',
      'Move for at least 150 minutes a week — walking with the stroller counts.',
      'Eat home-cooked meals with vegetables and fruit; limit fast food and sugary drinks.',
      'Drink enough water and keep a healthy weight.',
    ], tone: GuideTone.doThis),
    GuideSection('Healthy habits', [
      'Quit smoking and vaping — secondhand and thirdhand smoke harm babies.',
      'Limit alcohol and never drink when caring for the baby or driving.',
      'Put the phone away during family time.',
      'Keep your word — children learn from what you do, not just what you say.',
    ], tone: GuideTone.doThis),
    GuideSection('Hygiene', [
      'Wash hands with soap for 20 seconds before holding the baby and after diapers, toilet use and work.',
      'Change out of work clothes before cuddling the baby.',
      'Keep nails short and clean.',
      'Stay away from the baby or wear a mask when you are sick.',
    ], tone: GuideTone.doThis),
    GuideSection('Savings and money', [
      'Make a monthly budget: needs first, then savings, then wants.',
      'Build an emergency fund of at least 3 months of expenses, little by little.',
      'Keep PhilHealth, SSS or GSIS contributions updated.',
      'Plan for vaccines, checkups and school costs early.',
      'Avoid unnecessary debt and expensive "must-have" baby items.',
    ], tone: GuideTone.product),
    GuideSection('Being present', [
      'Share care: feeding, bathing, bedtime and checkups — not just "helping".',
      'Spend at least 15 minutes of one-on-one play each day.',
      'Respect and support your partner — children learn relationships from you.',
    ]),
  ],
  sources: [
    'WHO — Men\'s health; Tobacco and secondhand smoke',
    'CDC — Handwashing; Physical activity guidelines',
    'JAMA — Paternal perinatal depression (meta-analysis)',
    'UNICEF — Fathers and early childhood',
  ],
);