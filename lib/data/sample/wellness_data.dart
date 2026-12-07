import '../models/content_models.dart';

/// Mother's Wellness content that changes with the pregnancy week.
///
/// Written in plain language from public guidance by WHO, ACOG, CDC, NHS,
/// the U.S. FDA and the Philippine Department of Health (DOH). It is general
/// education, not a substitute for a prenatal checkup.

const wellnessIds = ['nutrition', 'rest', 'emotional', 'changes', 'prenatal', 'lifestyle'];

const wellnessTitles = {
  'nutrition': 'Nutrition',
  'rest': 'Rest & Sleep',
  'emotional': 'Emotional Wellness',
  'changes': 'Physical Changes',
  'prenatal': 'Prenatal Care',
  'lifestyle': 'Healthy Lifestyle',
};

/// 1, 2 or 3.
int trimesterOf(int week) => week <= 13 ? 1 : (week <= 27 ? 2 : 3);

const _triNames = ['', 'First trimester (weeks 1–13)', 'Second trimester (weeks 14–27)', 'Third trimester (weeks 28–40)'];

String trimesterName(int tri) => _triNames[tri.clamp(1, 3)];

/// Builds the wellness page for [id] at the given pregnancy [week].
/// [conditions] are the Mother's selected health conditions (Healthy Lifestyle).
GuideTopic wellnessTopic(String id, int week, {List<String> conditions = const []}) {
  final tri = trimesterOf(week);
  switch (id) {
    case 'nutrition':
      return _nutrition(tri);
    case 'rest':
      return _rest(tri);
    case 'emotional':
      return _emotional(tri);
    case 'changes':
      return _changes(tri);
    case 'prenatal':
      return _prenatal(tri, week);
    case 'lifestyle':
    default:
      return _lifestyle(tri, conditions);
  }
}

// =============================================================== Nutrition

GuideTopic _nutrition(int tri) {
  final now = switch (tri) {
    1 => const GuideSection('What to focus on now', [
        'You do not need extra calories yet — focus on quality, not quantity.',
        'Folic acid (400 mcg daily) is most important now to protect the baby\'s brain and spine.',
        'For nausea: eat small meals every 2–3 hours, try dry crackers before getting up, and avoid greasy or spicy food.',
        'Sip water, soup or ginger tea through the day so you do not get dehydrated.',
        'Vitamin B6 and ginger may ease nausea — ask your provider before taking supplements.',
      ], tone: GuideTone.doThis),
    2 => const GuideSection('What to focus on now', [
        'You need about 340 extra calories a day — for example, an extra cup of rice with fish and vegetables.',
        'Iron (27 mg daily) helps make extra blood. Eat lean meat, fish, eggs, monggo, malunggay and dark leafy greens.',
        'Pair iron foods with vitamin C (calamansi, guava, tomato) so your body absorbs more iron.',
        'Calcium (1,000 mg daily) builds baby\'s bones: milk, cheese, yogurt, dilis, tofu.',
        'Fiber and water help prevent constipation: brown rice, oats, fruits and vegetables.',
      ], tone: GuideTone.doThis),
    _ => const GuideSection('What to focus on now', [
        'You need about 450 extra calories a day during the third trimester.',
        'Eat smaller, more frequent meals — the baby presses on your stomach and can cause heartburn.',
        'Keep up protein (fish, chicken, eggs, beans) for baby\'s fast growth.',
        'Omega-3 from low-mercury fish (bangus, tilapia, sardines, salmon) supports the baby\'s brain and eyes — 2–3 servings a week.',
        'Limit very salty food if your feet and hands swell, and tell your provider about sudden swelling.',
      ], tone: GuideTone.doThis),
  };

  return GuideTopic(
    id: 'nutrition',
    title: 'Nutrition',
    subtitle: 'Eating well for you and your baby',
    intro:
        'What you eat gives your baby the building blocks to grow. Choose a variety of foods every day — rice or other grains, vegetables, fruits, protein foods and milk — and keep taking the prenatal vitamins your provider recommends.',
    sections: [
      now,
      const GuideSection('Check first: allergies and illnesses', [
        'If you have a food allergy (e.g. shrimp, crab, peanuts, eggs, milk), keep avoiding it — pregnancy does not make allergies safer.',
        'Lactose intolerant? Use lactose-free milk, yogurt, cheese, tofu or small fish with bones for calcium.',
        'Gestational diabetes or high blood sugar: follow your meal plan, limit sweets, sweet drinks and white rice portions.',
        'High blood pressure: limit salty foods like instant noodles, chips, processed meat and bagoong.',
        'Anemia: your provider may prescribe iron tablets — take them with water or juice, not with milk, tea or coffee.',
        'Kidney, thyroid or heart conditions need a personal diet plan — ask your doctor or a dietitian.',
      ], tone: GuideTone.warning),
      const GuideSection('Foods to avoid', [
        'Alcohol — no amount is known to be safe in pregnancy.',
        'High-mercury fish: shark, swordfish, king mackerel, tilefish, marlin, orange roughy and bigeye tuna.',
        'Raw or undercooked meat, chicken, eggs and seafood (kinilaw, sushi, half-cooked eggs, raw oysters).',
        'Unpasteurized milk and soft cheese made from it.',
        'Hotdogs, ham and deli meats unless heated until steaming hot.',
        'Raw sprouts (togue, alfalfa).',
        'Herbal teas and supplements that your provider has not approved.',
      ], tone: GuideTone.avoid),
      const GuideSection('Limit', [
        'Caffeine: less than 200 mg a day (about one 12-oz cup of brewed coffee). Tea, cola, chocolate and energy drinks have caffeine too.',
        'Sugary drinks, sweets and fried food — they add calories without nutrients.',
        'Canned tuna (light): up to 2–3 servings a week.',
      ], tone: GuideTone.info),
      const GuideSection('Food safety', [
        'Wash hands before cooking and eating, and after handling raw meat.',
        'Wash fruits and vegetables well under running water.',
        'Cook meat, chicken and eggs until fully done; reheat leftovers until steaming hot.',
        'Use separate chopping boards for raw meat and ready-to-eat food.',
        'Refrigerate leftovers within 2 hours, and do not eat food that smells or looks spoiled.',
        'Drink clean, safe water — boil it if you are not sure.',
      ], tone: GuideTone.doThis),
    ],
    sources: const [
      'ACOG — Nutrition During Pregnancy',
      'CDC — Folic Acid; Safer Food Choices for Pregnant Women',
      'U.S. FDA/EPA — Advice About Eating Fish',
      'WHO — Antenatal care recommendations (iron and folic acid)',
      'DOH Philippines — Nutrition guidelines for pregnant women',
    ],
  );
}

// =============================================================== Rest & sleep

GuideTopic _rest(int tri) {
  final position = switch (tri) {
    1 => const GuideSection('Sleeping position now', [
        'Any comfortable position is fine in early pregnancy — back, side or front.',
        'Start getting used to sleeping on your side, because it will be recommended later.',
        'Tender breasts? A soft supportive bra or lying on your side may feel better.',
      ], tone: GuideTone.doThis),
    2 => const GuideSection('Sleeping position now', [
        'From about week 16–20, sleeping on your side is more comfortable as your bump grows.',
        'Lying flat on your back for a long time can make you dizzy — if this happens, turn to your side.',
        'Put a pillow between your knees and a small pillow under your bump.',
        'Sleeping on your stomach becomes uncomfortable; it is not harmful, but your body will tell you to change.',
      ], tone: GuideTone.doThis),
    _ => const GuideSection('Sleeping position now', [
        'From 28 weeks, go to sleep on your side (left or right) — research links back-sleeping in late pregnancy to a higher risk of stillbirth.',
        'If you wake up on your back, do not worry — just turn back to your side.',
        'Use pillows: one between the knees, one behind your back, and one under the bump.',
        'Raise your head with an extra pillow if you have heartburn or shortness of breath.',
        'For naps, use the same side position.',
      ], tone: GuideTone.doThis),
  };

  final common = switch (tri) {
    1 => const GuideSection('Common sleep problems now', [
        'Feeling very tired is normal — rest or take short naps when you can.',
        'Waking up to urinate: drink most of your water earlier in the day.',
      ]),
    2 => const GuideSection('Common sleep problems now', [
        'Leg cramps: stretch your calves before bed and stay hydrated.',
        'Stuffy nose: try a saline spray and keep the room clean and well-ventilated.',
      ]),
    _ => const GuideSection('Common sleep problems now', [
        'Heartburn: avoid eating 2–3 hours before bed.',
        'Restless legs and back pain: gentle stretches and a warm (not hot) shower before bed.',
        'Frequent waking is common — rest during the day when you can.',
      ]),
  };

  return GuideTopic(
    id: 'rest',
    title: 'Rest & Sleep',
    subtitle: 'Sleeping safely and comfortably',
    intro:
        'Your body works hard to grow your baby, so rest is part of prenatal care. Aim for 7–9 hours of sleep and rest during the day when you feel tired.',
    sections: [
      position,
      common,
      const GuideSection('Good sleep habits', [
        'Keep the same bedtime and wake-up time each day.',
        'Keep your room cool, dark and quiet; use a fan for air flow.',
        'Put your phone away 30–60 minutes before sleeping.',
        'Gentle walking during the day helps you sleep better at night.',
      ], tone: GuideTone.doThis),
      const GuideSection('Avoid', [
        'Sleeping pills, antihistamines or herbal sleep aids unless your provider says they are safe.',
        'Caffeine in the afternoon or evening.',
        'Lying flat on your back for long periods after 28 weeks.',
      ], tone: GuideTone.avoid),
      const GuideSection('Call your provider if', [
        'You snore loudly with pauses in breathing or wake up gasping.',
        'You cannot sleep for many nights and feel very low or anxious.',
        'You notice fewer baby movements, especially in the third trimester.',
      ], tone: GuideTone.warning),
    ],
    sources: const [
      'NHS — Sleep and tiredness in pregnancy; Go to sleep on your side',
      'ACOG — Sleeping positions during pregnancy',
      'Tommy\'s / Sleep On Side campaign',
    ],
  );
}

// =============================================================== Emotional

GuideTopic _emotional(int tri) {
  final now = switch (tri) {
    1 => const GuideSection('What you may feel now', [
        'Mixed feelings — joy, worry, or shock — are normal, even in a planned pregnancy.',
        'Hormones and tiredness can cause mood swings and crying spells.',
        'Worry about miscarriage or the baby\'s health is common; ask your provider your questions.',
      ]),
    2 => const GuideSection('What you may feel now', [
        'Many women feel calmer and more energetic in the second trimester.',
        'Feeling the baby move can bring excitement and bonding.',
        'Worries about money, work or body changes may come up — talk about them early.',
      ]),
    _ => const GuideSection('What you may feel now', [
        'Excitement mixed with fear about labor is very normal.',
        'Discomfort and poor sleep can make you irritable or tearful.',
        'Nesting — a strong urge to clean and prepare — is common.',
      ]),
  };

  return GuideTopic(
    id: 'emotional',
    title: 'Emotional Wellness',
    subtitle: 'Caring for your feelings',
    intro:
        'Pregnancy changes your body, hormones and daily life, so your feelings may change quickly. Taking care of your mind is just as important as taking care of your body — and asking for help is a sign of strength.',
    sections: [
      now,
      const GuideSection('Ways to lift your mood', [
        'Take a short walk outside in the morning sun.',
        'Talk with your partner, a friend or other moms — you are not alone.',
        'Do something you enjoy every day: music, reading, praying, a hobby.',
        'Write down three good things that happened today.',
        'Eat regular meals and drink enough water — hunger and dehydration affect mood.',
      ], tone: GuideTone.doThis),
      const GuideSection('Relaxation you can try', [
        'Slow breathing: breathe in for 4 counts, hold for 2, breathe out for 6. Repeat 5 times.',
        'Prenatal yoga or gentle stretching (ask your provider first).',
        'Warm (not hot) bath or shower before bed.',
        'Listen to calm music and talk or sing to your baby.',
        'Relax your muscles from toes to head, one part at a time.',
      ], tone: GuideTone.doThis),
      const GuideSection('Things to avoid', [
        'Keeping worries to yourself — share them with someone you trust.',
        'Alcohol, smoking or other substances to cope with stress.',
        'Comparing your pregnancy with others on social media.',
        'Taking on too many tasks — it is okay to say no and ask for help.',
        'Reading scary stories online late at night; ask your provider instead.',
      ], tone: GuideTone.avoid),
      const GuideSection('Signs to get help (perinatal depression or anxiety)', [
        'Feeling sad, empty or hopeless most days for more than 2 weeks.',
        'Losing interest in things you used to enjoy.',
        'Constant worry or panic that you cannot control.',
        'Trouble sleeping even when you have the chance, or sleeping too much.',
        'Feeling worthless or guilty, or having thoughts of harming yourself.',
        'Talk to your OB, midwife or health center — depression in pregnancy is common and treatable.',
      ], tone: GuideTone.warning),
      const GuideSection('Need to talk to someone now?', [
        'NCMH Crisis Hotline (Philippines): 1553 (toll-free landline) — available 24/7.',
        'If you are in danger or thinking of harming yourself, call 911 or go to the nearest hospital.',
      ], tone: GuideTone.warning),
    ],
    sources: const [
      'ACOG — Perinatal Depression',
      'WHO — Maternal mental health',
      'NHS — Mental health in pregnancy',
      'National Center for Mental Health (NCMH) Philippines — Crisis Hotline',
    ],
  );
}

// =============================================================== Physical changes

GuideTopic _changes(int tri) {
  final now = switch (tri) {
    1 => const GuideSection('Changes you may notice now', [
        'Nausea and vomiting (morning sickness).',
        'Tender, larger breasts.',
        'Tiredness and needing to urinate more often.',
        'Acne or oily skin from hormones.',
        'Bloating and constipation.',
      ]),
    2 => const GuideSection('Changes you may notice now', [
        'A growing bump and possible stretch marks on belly, breasts and thighs.',
        'Darker skin: a line on the belly (linea nigra), darker nipples, or patches on the face (melasma).',
        'Round ligament pain — a sharp pull at the sides of the belly.',
        'Bleeding gums and a stuffy nose.',
        'Leg cramps and mild back pain.',
      ]),
    _ => const GuideSection('Changes you may notice now', [
        'Back and pelvic pain as the baby grows.',
        'Swollen feet and ankles.',
        'Itchy skin on the stretching belly.',
        'Shortness of breath and heartburn.',
        'Braxton Hicks (practice) contractions.',
        'Leaking a little urine when you laugh or cough.',
      ]),
  };

  return GuideTopic(
    id: 'changes',
    title: 'Physical Changes',
    subtitle: 'Understanding your body',
    intro:
        'Your body changes every week to make room for your baby. Most changes are normal and go away after birth. Here is what to expect now, how to prepare, how to care for yourself, and which products are safer to use.',
    sections: [
      now,
      const GuideSection('Before the changes — prepare', [
        'Moisturize belly, breasts and thighs daily to keep skin soft (it may not fully prevent stretch marks).',
        'Wear a supportive, well-fitting bra and buy loose, breathable clothes.',
        'Use sunscreen every day — sun makes dark patches worse.',
        'Practice good posture and start pelvic floor (Kegel) exercises.',
      ], tone: GuideTone.doThis),
      const GuideSection('When the changes happen — what helps', [
        'Back pain: wear flat, supportive shoes, bend your knees to lift, and use a pillow behind your back.',
        'Swelling: rest with your feet up and avoid standing for a long time.',
        'Itchy skin: lukewarm showers, gentle soap and fragrance-free moisturizer.',
        'Constipation: more water, fruits, vegetables and walking.',
        'Heartburn: small meals and stay upright after eating.',
      ], tone: GuideTone.doThis),
      const GuideSection('After birth', [
        'Stretch marks fade to silver-white over months.',
        'Linea nigra and melasma usually lighten within a few months after delivery.',
        'Hair may shed more around 3–4 months after birth — this is normal and temporary.',
        'Ask about postnatal pelvic floor exercises to help with leaking urine.',
      ]),
      const GuideSection('Generally safer products (check labels)', [
        'Fragrance-free, gentle moisturizers (e.g. with petroleum jelly, ceramides, shea or cocoa butter).',
        'Mineral sunscreen with zinc oxide or titanium dioxide, SPF 30 or higher.',
        'Mild, soap-free cleansers.',
        'Azelaic acid or products your dermatologist recommends for acne.',
        'Cotton maternity underwear and a supportive maternity belt if your back hurts.',
      ], tone: GuideTone.product),
      const GuideSection('Avoid during pregnancy', [
        'Retinoids: tretinoin, retinol, adapalene, tazarotene — and isotretinoin (very harmful to the baby).',
        'High-dose salicylic acid peels and oral acne medicines.',
        'Hydroquinone whitening creams.',
        'Skin products with mercury (some unregistered whitening creams) — check that products are FDA Philippines-registered.',
        'Hair chemical treatments in the first trimester; ask your provider first.',
      ], tone: GuideTone.avoid),
      const GuideSection('Allergy and skin-reaction warnings', [
        'Pregnancy can make skin more sensitive — even products you used before may cause reactions.',
        'Patch test new products: put a small amount inside your arm and wait 24–48 hours.',
        'Stop using a product if you get redness, burning, rash or swelling.',
        'Severe itching of the hands and feet, especially at night, can be a liver condition (cholestasis) — call your provider.',
        'Get help right away for hives with face or lip swelling, or trouble breathing.',
      ], tone: GuideTone.warning),
    ],
    sources: const [
      'ACOG — Skin conditions during pregnancy',
      'American Academy of Dermatology — Skin care during pregnancy',
      'NHS — Common health problems in pregnancy',
      'FDA Philippines — Advisories on mercury-containing cosmetics',
    ],
  );
}

// =============================================================== Prenatal care

GuideTopic _prenatal(int tri, int week) {
  final now = switch (tri) {
    1 => const GuideSection('Checkups and tests now', [
        'First prenatal visit as early as possible (before 12 weeks): history, weight, blood pressure.',
        'Blood tests: blood type, hemoglobin (anemia), blood sugar, HIV, hepatitis B and syphilis.',
        'Urine test for infection and protein.',
        'Early ultrasound to confirm the due date and heartbeat.',
        'Start folic acid and iron as advised.',
      ], tone: GuideTone.doThis),
    2 => const GuideSection('Checkups and tests now', [
        'Visits about every 4 weeks: blood pressure, weight, baby\'s heartbeat and belly measurement.',
        'Anatomy ultrasound at 18–22 weeks to check the baby\'s organs and growth.',
        'Glucose screening for gestational diabetes at 24–28 weeks.',
        'Tetanus-diphtheria (Td) or Tdap vaccine as scheduled by your health center.',
      ], tone: GuideTone.doThis),
    _ => const GuideSection('Checkups and tests now', [
        'Visits every 2 weeks from 28–36 weeks, then every week until birth.',
        'Tdap vaccine between 27 and 36 weeks to protect the baby from whooping cough.',
        'Group B Strep (GBS) test at 36–37 weeks.',
        'Check baby\'s position and plan where and how you will give birth.',
        'Count baby\'s kicks daily and report fewer movements.',
      ], tone: GuideTone.doThis),
  };

  return GuideTopic(
    id: 'prenatal',
    title: 'Prenatal Care',
    subtitle: 'Checkups, tests and vaccines',
    intro:
        'Regular checkups help find and treat problems early. The WHO recommends at least 8 prenatal contacts during pregnancy. Bring your mother\'s book (prenatal record) to every visit.',
    sections: [
      now,
      const GuideSection('Usual visit schedule', [
        'Up to 28 weeks: about every 4 weeks.',
        '28–36 weeks: about every 2 weeks.',
        '36 weeks to birth: every week.',
        'Your provider may ask you to come more often if you have a health condition.',
      ]),
      const GuideSection('Vaccines in pregnancy', [
        'Tdap (or Td) — whooping cough and tetanus protection; Tdap is best given at 27–36 weeks.',
        'Flu vaccine — safe in any trimester during flu season.',
        'COVID-19 vaccine — recommended; ask your provider.',
        'RSV vaccine at 32–36 weeks where available, to protect the newborn.',
        'Avoid live vaccines (MMR, varicella) during pregnancy.',
      ], tone: GuideTone.product),
      const GuideSection('Questions to ask at your next visit', [
        'Is my weight gain and blood pressure normal?',
        'Which vitamins and medicines are safe for me?',
        'When is my next test or ultrasound?',
        'What should I do if I have a warning sign?',
        'Which hospital or birthing center should I go to? Do I have PhilHealth coverage?',
      ], tone: GuideTone.info),
      const GuideSection('Warning signs — go to the hospital right away', [
        'Vaginal bleeding or fluid leaking.',
        'Severe headache, blurred vision or seeing spots.',
        'Sudden swelling of the face, hands or feet.',
        'Severe belly pain or regular contractions before 37 weeks.',
        'Fever, chills or burning when urinating.',
        'Fewer or no baby movements (after about 24 weeks).',
        'Seizures, fainting or trouble breathing.',
      ], tone: GuideTone.warning),
    ],
    sources: const [
      'WHO — Recommendations on antenatal care for a positive pregnancy experience (2016)',
      'ACOG — Routine tests during pregnancy',
      'CDC — Vaccines during pregnancy',
      'DOH Philippines — Maternal care package / Mother and Child Book',
    ],
  );
}

// =============================================================== Healthy lifestyle

/// Conditions the Mother can select. Advice shown is only what is generally
/// allowed with that condition; she should still follow her doctor.
const healthConditions = <HealthCondition>[
  HealthCondition('gdm', 'Gestational diabetes / high blood sugar', [
    'Walk for 10–15 minutes after meals — it helps lower blood sugar.',
    'Eat 3 small meals and 2–3 snacks at regular times; do not skip meals.',
    'Choose brown rice, oats and vegetables; limit white rice, bread, sweets and sweet drinks.',
    'Check your blood sugar as instructed and bring the log to your checkups.',
  ]),
  HealthCondition('bp', 'High blood pressure / preeclampsia', [
    'Only do light activity (like short walks) if your doctor allows it; stop if you feel dizzy or get a headache.',
    'Limit salty and processed foods.',
    'Rest on your side and check your blood pressure as advised.',
    'Go to the hospital right away for severe headache, vision changes, or upper belly pain.',
  ]),
  HealthCondition('anemia', 'Anemia (low hemoglobin)', [
    'Take iron tablets as prescribed, with water or calamansi juice — not with milk, tea or coffee.',
    'Eat iron-rich foods: lean meat, liver (small amounts), eggs, monggo, malunggay, kangkong.',
    'Rest when you feel tired or dizzy; stand up slowly.',
    'Gentle walks are fine; avoid hard exercise until your hemoglobin improves.',
  ]),
  HealthCondition('placenta', 'Placenta previa / risk of preterm labor', [
    'Avoid exercise, heavy lifting and long standing unless your doctor says it is okay.',
    'Ask your doctor whether sex is allowed.',
    'Rest often and keep hospital transport ready.',
    'Any bleeding or regular tightening of the belly — go to the hospital right away.',
  ]),
  HealthCondition('thyroid', 'Thyroid problem', [
    'Take your thyroid medicine at the same time every day, on an empty stomach.',
    'Take iron and calcium at least 4 hours apart from your thyroid medicine.',
    'Regular, moderate activity is usually fine.',
    'Keep your thyroid blood test appointments.',
  ]),
  HealthCondition('asthma', 'Asthma', [
    'Keep using your controller inhaler — controlled asthma is safer for the baby than uncontrolled asthma.',
    'Always carry your reliever inhaler, including when you exercise.',
    'Avoid smoke, dust and strong smells that trigger attacks.',
    'Get the flu vaccine.',
  ]),
  HealthCondition('allergy', 'Food allergies', [
    'Keep avoiding foods you are allergic to, and read labels.',
    'Replace missing nutrients: e.g. if allergic to milk, get calcium from tofu, dilis or fortified drinks.',
    'Carry your allergy medicine as prescribed and tell your provider about past reactions.',
  ]),
  HealthCondition('heart', 'Heart or lung disease', [
    'Follow your specialist\'s activity plan — do not start new exercise on your own.',
    'Rest often and avoid getting too tired.',
    'Report shortness of breath at rest, chest pain or fainting right away.',
  ]),
];

/// General lifestyle tips, each hidden for conditions where it may not be safe.
const _generalLifestyle = <(String, List<String>)>[
  ('Aim for about 150 minutes of moderate activity a week (e.g. 30 minutes, 5 days) — brisk walking, swimming or prenatal yoga.',
      ['bp', 'placenta', 'heart']),
  ('If you were active before pregnancy, you can usually continue with changes — avoid contact sports and activities with a risk of falling.',
      ['bp', 'placenta', 'heart']),
  ('Pelvic floor (Kegel) exercises: squeeze for 5 seconds, relax, 10 times, 3 times a day.', ['placenta']),
  ('Drink about 8–12 glasses of water a day.', []),
  ('Do not smoke and stay away from secondhand smoke and vape.', []),
  ('No alcohol or illegal drugs.', []),
  ('Take medicines, vitamins or herbal products only if your provider approves them.', []),
  ('Wash hands often and avoid people who are sick.', []),
  ('Wear your seatbelt below the bump and across the chest.', []),
  ('Avoid hot tubs, saunas and very hot baths.', []),
  ('Avoid cleaning cat litter, and wear gloves when gardening (toxoplasmosis).', []),
  ('Avoid heavy lifting and strong chemicals such as pesticides.', []),
];

GuideTopic _lifestyle(int tri, List<String> conditions) {
  final hasNone = conditions.isEmpty || conditions.contains('none');
  final selected = healthConditions.where((c) => conditions.contains(c.id)).toList();
  final general = _generalLifestyle
      .where((t) => hasNone || !t.$2.any(conditions.contains))
      .map((t) => t.$1)
      .toList();

  final weightAndActivity = switch (tri) {
    1 => const GuideSection('This trimester', [
        'Weight gain is usually small now: about 0.5–2 kg in the first 13 weeks.',
        'If you feel tired or nauseous, shorter walks are fine — something is better than nothing.',
        'Avoid getting overheated; exercise in the cooler part of the day.',
      ]),
    2 => const GuideSection('This trimester', [
        'Most women gain about 0.4–0.5 kg per week now (less if you started overweight).',
        'After 16–20 weeks, avoid exercises lying flat on your back for long periods.',
        'Choose walking, swimming, stationary cycling or prenatal classes.',
      ]),
    _ => const GuideSection('This trimester', [
        'Keep moving with gentle walks and stretches, but slow down when you need to.',
        'Your balance changes — wear flat shoes and avoid ladders and slippery floors.',
        'Plan rest breaks in your day and prepare for leave from work.',
      ]),
  };

  return GuideTopic(
    id: 'lifestyle',
    title: 'Healthy Lifestyle',
    subtitle: 'Daily habits that help',
    intro:
        'Healthy daily habits help you feel better and lower the risk of problems. Select any health conditions you have below so the app only shows lifestyle advice that is generally allowed for you. Your doctor\'s advice always comes first.',
    sections: [
      weightAndActivity,
      for (final c in selected) GuideSection('With ${c.label.toLowerCase()}', c.advice, tone: GuideTone.doThis),
      GuideSection(hasNone ? 'Healthy habits for everyone' : 'Other habits that are allowed for you', general,
          tone: GuideTone.doThis),
      if (!hasNone)
        const GuideSection('Before you start any exercise', [
          'Because you have a health condition, ask your doctor what type and how much activity is safe for you.',
        ], tone: GuideTone.warning),
      const GuideSection('Stop exercising and call your provider if', [
        'Vaginal bleeding or fluid leaking.',
        'Dizziness, chest pain, or shortness of breath before starting.',
        'Headache, calf pain or swelling.',
        'Regular painful contractions.',
      ], tone: GuideTone.warning),
    ],
    sources: const [
      'ACOG — Physical Activity and Exercise During Pregnancy and the Postpartum Period',
      'WHO — Guidelines on physical activity (pregnant women)',
      'Institute of Medicine — Weight gain during pregnancy',
      'CDC — Healthy pregnancy tips',
    ],
  );
}