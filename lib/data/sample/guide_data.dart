import '../models/content_models.dart';

/// "Taking Care of Mom" guides.
const momCareGuides = <GuideArticle>[
  GuideArticle(id: 'nutrition', kind: ArticleKind.momCare, title: 'Nutrition', subtitle: 'Eating well for two',
      intro: 'Eating a variety of foods gives you and your baby the nutrients you both need.',
      tips: ['Fill half your plate with vegetables and fruit.', 'Include protein like fish, eggs, beans or lean meat daily.', 'Take prenatal vitamins as your provider advises.'],
      reminder: 'Ask your provider before taking any new supplement.'),
  GuideArticle(id: 'rest', kind: ArticleKind.momCare, title: 'Rest and Sleep', subtitle: 'Feeling rested and comfortable',
      intro: 'Pregnancy can make you more tired than usual, especially in the first and third trimesters.',
      tips: ['Keep a regular sleep schedule.', 'Side-sleeping with a pillow between your knees can feel more comfortable.', 'Take short rests during the day when you can.'],
      reminder: 'Tell your provider if you have trouble sleeping most nights.'),
  GuideArticle(id: 'prenatal', kind: ArticleKind.momCare, title: 'Prenatal Care', subtitle: 'Checkups and what to expect',
      intro: 'Regular checkups help your provider track your health and your baby’s growth.',
      tips: ['Attend every scheduled appointment.', 'Bring a list of questions and the medicines you take.', 'Keep your records and lab results in one folder.'],
      reminder: 'Do not skip checkups, even when you feel well.'),
  GuideArticle(id: 'emotional', kind: ArticleKind.momCare, title: 'Emotional Wellness', subtitle: 'Caring for your feelings',
      intro: 'Mood changes are common during pregnancy and after birth.',
      tips: ['Talk openly with your partner, family or friends.', 'Make time for things that relax you.', 'Join a mothers’ group or prenatal class.'],
      reminder: 'If you feel sad or anxious most days for two weeks or more, talk to your provider.'),
  GuideArticle(id: 'changes', kind: ArticleKind.momCare, title: 'Pregnancy Changes', subtitle: 'Understanding your body',
      intro: 'Your body changes a lot over 40 weeks to support your growing baby.',
      tips: ['Expect weight gain, breast changes and a growing belly.', 'Backaches, heartburn and swollen feet are common later on.', 'Wear comfortable shoes and loose clothing.'],
      reminder: 'Sudden swelling of the face or hands needs a call to your provider.'),
  GuideArticle(id: 'lifestyle', kind: ArticleKind.momCare, title: 'Healthy Lifestyle', subtitle: 'Daily habits that help',
      intro: 'Healthy daily habits support a smoother pregnancy.',
      tips: ['Stay active with walks if your provider approves.', 'Drink water throughout the day.', 'Wash your hands often.'],
      reminder: 'Avoid alcohol, smoking and secondhand smoke.'),
  GuideArticle(id: 'safety', kind: ArticleKind.momCare, title: 'Pregnancy Safety', subtitle: 'What to avoid',
      intro: 'Some foods, medicines and activities are best avoided during pregnancy.',
      tips: ['Avoid raw or undercooked meat, eggs and seafood.', 'Check with your provider before taking any medicine.', 'Wear your seatbelt below the belly, across the hips.'],
      reminder: 'Call your provider for bleeding, severe pain, or reduced baby movement.'),
  GuideArticle(id: 'labor', kind: ArticleKind.momCare, title: 'Preparing for Labor', subtitle: 'Getting ready for the big day',
      intro: 'Preparing early helps you feel calmer when labor begins.',
      tips: ['Pack your hospital bag by about week 36.', 'Plan your route and who will drive you.', 'Learn the signs of labor: regular contractions, water breaking, lower back pain.'],
      reminder: 'Ask your provider when you should go to the hospital.'),
];

/// "Learn How to Care for Your Baby" guides (mother).
const babyCareGuides = <GuideArticle>[
  GuideArticle(id: 'essentials', kind: ArticleKind.babyCare, title: 'Newborn Essentials', subtitle: 'What you need at home',
      intro: 'A few basic items make the first weeks easier.',
      tips: ['Diapers, wipes and a changing area.', 'Soft, weather-appropriate clothes.', 'A crib or bassinet with a firm, flat mattress.'],
      reminder: 'Wash baby clothes before first use with a mild detergent.'),
  GuideArticle(id: 'breast', kind: ArticleKind.babyCare, title: 'Breastfeeding', subtitle: 'Latch and feeding times',
      intro: 'Breast milk gives your baby nutrition and protection from illness.',
      tips: ['Feed on demand — about 8 to 12 times a day for newborns.', 'Help baby latch onto the areola, not just the nipple.', 'Watch for plenty of wet diapers each day.'],
      reminder: 'Ask a lactation counselor or your provider if feeding hurts or baby is not gaining weight.'),
  GuideArticle(id: 'bottle', kind: ArticleKind.babyCare, title: 'Bottle Feeding', subtitle: 'Formula or pumped milk',
      intro: 'Bottle feeding works for formula or pumped breast milk.',
      tips: ['Wash and sterilize bottles as instructed.', 'Prepare formula exactly as the label says.', 'Hold baby semi-upright and never prop the bottle.'],
      reminder: 'Throw away leftover milk after a feeding.'),
  GuideArticle(id: 'bath', kind: ArticleKind.babyCare, title: 'Bathing', subtitle: 'Safe bath time', tipsLabel: 'Step by step',
      intro: 'Newborns don’t need a bath every day.',
      tips: ['Give sponge baths until the cord stump falls off.', 'Test water with your wrist or elbow — warm, not hot.', 'Keep one hand on baby at all times.'],
      reminder: 'Never leave baby alone in water, even for a moment.'),
  GuideArticle(id: 'diaper', kind: ArticleKind.babyCare, title: 'Diaper Changing', subtitle: 'A clean, quick routine', tipsLabel: 'Step by step',
      intro: 'Newborns may need 8 to 10 diaper changes a day.',
      tips: ['Gather all supplies before you start.', 'Wipe front to back and let skin air-dry.', 'Use a barrier cream if the skin looks red.'],
      reminder: 'Keep a hand on baby when on a raised surface.'),
  GuideArticle(id: 'cord', kind: ArticleKind.babyCare, title: 'Umbilical Cord Care', subtitle: 'Until the stump falls off',
      intro: 'The cord stump usually falls off within 1 to 3 weeks.',
      tips: ['Keep the stump clean and dry.', 'Fold the diaper below the stump.', 'Let it fall off on its own.'],
      reminder: 'See a doctor for redness, swelling, a bad smell or discharge.'),
  GuideArticle(id: 'sleep', kind: ArticleKind.babyCare, title: 'Baby Sleep', subtitle: 'Safe sleep habits',
      intro: 'Safe sleep habits lower the risk of sudden infant death syndrome (SIDS).',
      tips: ['Always place baby on their back to sleep.', 'Use a firm, flat mattress with only a fitted sheet.', 'Share a room, not a bed, for the first months.'],
      reminder: 'Keep pillows, blankets and toys out of the crib.'),
  GuideArticle(id: 'hygiene', kind: ArticleKind.babyCare, title: 'Baby Hygiene', subtitle: 'Daily clean-up',
      intro: 'Simple daily care keeps baby clean and comfortable.',
      tips: ['Wipe baby’s face and neck folds daily.', 'Trim nails with baby scissors or a file.', 'Wash your hands before handling baby.'],
      reminder: 'Clean only the outer ear — never put anything inside.'),
  GuideArticle(id: 'bsafety', kind: ArticleKind.babyCare, title: 'Baby Safety', subtitle: 'A safe home and car',
      intro: 'Babies explore quickly, so a safe home matters.',
      tips: ['Use a rear-facing car seat for every ride.', 'Never leave baby alone on a bed or couch.', 'Keep small objects and cords out of reach.'],
      reminder: 'Never shake a baby.'),
  GuideArticle(id: 'medical', kind: ArticleKind.babyCare, title: 'When to Seek Medical Help', subtitle: 'Warning signs',
      intro: 'Know the signs that need prompt medical attention.',
      tips: ['Fever in a baby under 3 months.', 'Trouble breathing, bluish lips, or very floppy body.', 'Fewer wet diapers, refusing to feed, or nonstop crying.'],
      reminder: 'In an emergency, go to the nearest hospital right away.'),
];

/// Father: "How Can I Support Mom?"
const supportGuides = <GuideArticle>[
  GuideArticle(id: 'sup-emotional', kind: ArticleKind.support, title: 'Emotional Support', subtitle: 'Listening and being there',
      intro: 'Pregnancy brings many emotions. Feeling heard helps Mom feel safe and supported.',
      tips: ['Listen to her concerns.', 'Show understanding and patience.', 'Ask how she feels.', 'Make her feel supported.', 'Spend quality time together.'],
      reminder: 'Tonight, ask “What was the hardest part of your day?” and just listen.',
      task: 'Ask Mom how she’s really feeling', canBookmark: false),
  GuideArticle(id: 'sup-physical', kind: ArticleKind.support, title: 'Physical Support', subtitle: 'Sharing the load at home',
      intro: 'Pregnancy is tiring. Taking on more tasks lets Mom rest.',
      tips: ['Help with household chores.', 'Assist with daily tasks.', 'Help prepare meals.', 'Support her rest.', 'Help with errands.'],
      reminder: 'Cook dinner and wash the dishes without being asked.',
      task: 'Cook dinner and do the dishes', canBookmark: false),
  GuideArticle(id: 'sup-pregnancy', kind: ArticleKind.support, title: 'Pregnancy Support', subtitle: 'Being part of the journey',
      intro: 'Being involved in pregnancy care helps you both prepare.',
      tips: ['Accompany her to appointments.', 'Learn about pregnancy stages.', 'Help prepare for childbirth.', 'Prepare baby essentials.', 'Help organize important documents.'],
      reminder: 'Put the next checkup in your calendar and plan to go with her.',
      task: 'Add the next checkup to my calendar', canBookmark: false),
  GuideArticle(id: 'sup-communication', kind: ArticleKind.support, title: 'Communication', subtitle: 'Deciding things together',
      intro: 'Talking openly helps you make decisions as a team.',
      tips: ['Talk about parenting plans.', 'Discuss responsibilities.', 'Listen to each other’s needs.', 'Share preparations.', 'Make decisions together.'],
      reminder: 'Set aside 15 minutes this week to talk about baby names or your birth plan.',
      task: 'Plan a 15-minute talk about baby plans', canBookmark: false),
];

/// Father: newborn care guides.
const newbornGuides = <GuideArticle>[
  GuideArticle(id: 'nb-hold', kind: ArticleKind.newborn, title: 'How to Hold a Newborn', tipsLabel: 'Step by step',
      intro: 'Holding your baby safely builds confidence and bonding.',
      tips: ['Support the baby’s head and neck.', 'Hold the baby securely against your body.', 'Move gently and carefully.', 'Keep the baby’s nose and mouth uncovered.'],
      reminder: 'Never shake a baby.'),
  GuideArticle(id: 'nb-diaper', kind: ArticleKind.newborn, title: 'Diaper Changing', tipsLabel: 'Step by step',
      intro: 'Newborns may need 8 to 10 diaper changes a day.',
      tips: ['Gather all supplies before you start.', 'Wipe front to back and let skin air-dry.', 'Use a barrier cream if the skin looks red.'],
      reminder: 'Keep one hand on baby when on a raised surface.'),
  GuideArticle(id: 'nb-bath', kind: ArticleKind.newborn, title: 'Bathing', tipsLabel: 'Step by step',
      intro: 'Newborns don’t need a bath every day.',
      tips: ['Give sponge baths until the cord stump falls off.', 'Test water with your wrist or elbow — warm, not hot.', 'Keep one hand on baby at all times.'],
      reminder: 'Never leave baby alone in water, even for a moment.'),
  GuideArticle(id: 'nb-feeding', kind: ArticleKind.newborn, title: 'Feeding Support', tipsLabel: 'Step by step',
      intro: 'Feeding is teamwork, whether Mom breastfeeds or baby takes a bottle.',
      tips: ['Bring Mom water and a snack while she feeds.', 'Take over burping and diaper changes after feeds.', 'Learn to prepare bottles safely if baby uses them.'],
      reminder: 'Ask your pediatrician if you have questions about feeding.'),
  GuideArticle(id: 'nb-burp', kind: ArticleKind.newborn, title: 'Burping', tipsLabel: 'Step by step',
      intro: 'Burping helps release air swallowed during feeding.',
      tips: ['Hold baby upright against your shoulder.', 'Gently pat or rub baby’s back.', 'Try burping halfway through and after feeds.'],
      reminder: 'Keep a cloth on your shoulder for spit-up.'),
  GuideArticle(id: 'nb-sleep', kind: ArticleKind.newborn, title: 'Baby Sleep and Safety', tipsLabel: 'Step by step',
      intro: 'Safe sleep habits lower the risk of sudden infant death syndrome (SIDS).',
      tips: ['Always place baby on their back to sleep.', 'Use a firm, flat mattress with only a fitted sheet.', 'Share a room, not a bed, for the first months.'],
      reminder: 'Keep pillows, blankets and toys out of the crib.'),
  GuideArticle(id: 'nb-crying', kind: ArticleKind.newborn, title: 'Crying and Comforting', tipsLabel: 'Step by step',
      intro: 'Crying is how babies communicate.',
      tips: ['Check if baby is hungry, needs a change, or is too warm or cold.', 'Try gentle rocking, swaddling or soft shushing.', 'If you feel frustrated, put baby safely in the crib and take a short break.'],
      reminder: 'Never shake a baby. Call the doctor if crying seems unusual or nonstop.'),
  GuideArticle(id: 'nb-hygiene', kind: ArticleKind.newborn, title: 'Hygiene', tipsLabel: 'Step by step',
      intro: 'Simple daily care keeps baby clean and comfortable.',
      tips: ['Wipe baby’s face and neck folds daily.', 'Trim nails with baby scissors or a file.', 'Wash your hands before handling baby.'],
      reminder: 'Clean only the outer ear — never put anything inside.'),
  GuideArticle(id: 'nb-medical', kind: ArticleKind.newborn, title: 'When to Seek Medical Help', tipsLabel: 'Step by step',
      intro: 'Know the signs that need prompt medical attention.',
      tips: ['Fever in a baby under 3 months.', 'Trouble breathing, bluish lips, or a very floppy body.', 'Fewer wet diapers, refusing to feed, or nonstop crying.'],
      reminder: 'In an emergency, go to the nearest hospital right away.'),
];

/// Father learning guide articles.
const learnGuides = <GuideArticle>[
  GuideArticle(id: 'learn-understanding', kind: ArticleKind.learn, title: 'Understanding Pregnancy',
      intro: 'Knowing what Mom is going through helps you support her better.',
      tips: ['First trimester: tiredness and nausea are common.', 'Second trimester: energy often returns and the bump grows.', 'Third trimester: sleep gets harder and checkups become more frequent.'],
      reminder: 'Read the weekly update together each week.'),
  GuideArticle(id: 'learn-preparing', kind: ArticleKind.learn, title: 'Preparing for Baby',
      intro: 'Getting ready early lowers stress before the due date.',
      tips: ['Set up a safe sleeping area.', 'Stock diapers, wipes and baby clothes.', 'Pack the hospital bag and plan transportation.'],
      reminder: 'Use the Baby Preparation checklist in Tasks.'),
  GuideArticle(id: 'learn-fatherhood', kind: ArticleKind.learn, title: 'Responsible Fatherhood',
      intro: 'Involved fathers help children feel secure and confident.',
      tips: ['Spend time with your child every day.', 'Share care tasks like feeding, bathing and bedtime.', 'Model kindness and patience.'],
      reminder: 'Being present matters more than being perfect.'),
  GuideArticle(id: 'learn-dadhelp', kind: ArticleKind.learn, title: 'How Dad Can Help',
      intro: 'Pregnancy is easier when both parents share the load. Here are simple ways Dad can support you.',
      tips: ['Help plan and prepare healthy meals.', 'Take on more household chores.', 'Come along to prenatal appointments.', 'Listen, encourage you and help you rest.'],
      reminder: 'Talk together about what kind of help you need most.'),
];

/// Info pages from Profile settings.
const infoPages = <GuideArticle>[
  GuideArticle(id: 'disclaimer', kind: ArticleKind.info, title: 'Medical Disclaimer', tipsLabel: 'Please note', canBookmark: false,
      intro: 'Baby Growth Tracker provides general educational information only.',
      tips: ['It does not replace professional medical advice, prenatal care, or pediatric consultations.', 'Always consult a qualified healthcare provider about your family’s health.', 'In an emergency, go to the nearest hospital.']),
  GuideArticle(id: 'about', kind: ArticleKind.info, title: 'About Baby Growth Tracker', tipsLabel: 'What you can do', canBookmark: false,
      intro: 'A parenting companion for mothers and fathers, from pregnancy to early childhood (3–6 years).',
      tips: ['Week-by-week pregnancy tracking.', 'Separate guides for Mom and Dad, plus a shared baby profile.', 'Recipes, checklists, reminders and a parent community.']),
  GuideArticle(id: 'privacy', kind: ArticleKind.info, title: 'Privacy Policy', tipsLabel: 'Summary', canBookmark: false,
      intro: 'Your information stays private and is only used to personalize your experience.',
      tips: ['We store your profile and baby details securely.', 'We never sell your personal information.', 'You can delete your account anytime.']),
];

GuideArticle findArticle(String id) {
  for (final list in [momCareGuides, babyCareGuides, supportGuides, newbornGuides, learnGuides, infoPages]) {
    for (final a in list) {
      if (a.id == id) return a;
    }
  }
  return infoPages.first;
}

/// Profile → About Baby Growth Tracker.
const aboutTopic = GuideTopic(
  id: 'about',
  title: 'About Baby Growth Tracker',
  subtitle: 'Your companion from pregnancy to early childhood',
  intro:
      'Baby Growth Tracker is a free app for mothers and fathers. It helps you follow your pregnancy week by week, '
      'learn how to care for yourself and your baby, and grow together as parents until your child is about 6 years old. '
      'Everything is written in simple, everyday words so it is easy to understand.',
  sections: [
    GuideSection('Who it is for', [
      'Mothers — during pregnancy and after the baby is born.',
      'Fathers — to understand what Mom is going through and how to help.',
      'Mom and Dad can link their accounts so Dad sees the same pregnancy week, due date and baby details.',
    ]),
    GuideSection('What you can do', [
      'Follow your baby\'s growth for all 40 weeks, with a picture of the baby\'s size each week.',
      'Read Mother\'s Wellness guides that change with your trimester: nutrition, sleep, feelings, body changes, prenatal care and healthy lifestyle.',
      'Use daily checklists for Mom\'s care and Dad\'s tasks, and a Baby Preparation checklist you can edit.',
      'Learn newborn care, child development milestones and parenting tips for each age.',
      'Find healthy recipes for Mom and for little ones.',
      'Ask questions and share experiences in the Parent Community with other moms and dads.',
      'See your upcoming reminders under the bell icon.',
    ], tone: GuideTone.doThis),
    GuideSection('How your information is kept', [
      'Your account is protected by your email and password (Firebase Authentication by Google).',
      'Your profile and progress are saved in a secure online database so you can log in on another device.',
      'Only you can see your profile. Linked Dads only see Mom\'s pregnancy and baby details — not her password or private notes.',
      'You can change your password or delete your profile anytime in Profile.',
    ]),
    GuideSection('Where the information comes from', [
      'World Health Organization (WHO) and UNICEF.',
      'U.S. Centers for Disease Control and Prevention (CDC).',
      'American College of Obstetricians and Gynecologists (ACOG) and American Academy of Pediatrics (AAP).',
      'UK National Health Service (NHS).',
      'Philippine Department of Health (DOH).',
    ]),
    GuideSection('Please remember', [
      'This app is for learning and planning only. It does not diagnose, treat or replace your doctor, midwife or pediatrician.',
    ], tone: GuideTone.warning),
  ],
);

/// Profile → Medical Disclaimer.
const disclaimerTopic = GuideTopic(
  id: 'disclaimer',
  title: 'Medical Disclaimer',
  subtitle: 'Please read before using the health information',
  intro:
      'The information in Baby Growth Tracker is for general education only. It is based on public guidance from health '
      'organizations such as the WHO, CDC, ACOG, AAP, NHS and the Philippine Department of Health, but it is not medical '
      'advice and is not a substitute for professional care.',
  sections: [
    GuideSection('Not a replacement for your healthcare provider', [
      'The app does not diagnose, treat, cure or prevent any illness.',
      'Always follow the advice of your doctor, midwife, nurse or pediatrician — they know your health history.',
      'Do not stop, start or change any medicine, vitamin, diet or exercise because of something you read in the app.',
      'Keep going to all your prenatal and well-baby checkups, even if you feel fine.',
    ]),
    GuideSection('About the numbers and pictures', [
      'Baby sizes, weights, weight-gain ranges and milestones are averages. Every pregnancy and every child is different.',
      'The fruit pictures are simple drawings to help you imagine the size — they are not medical images.',
      'Your ultrasound and checkups give the most accurate information about your baby.',
    ]),
    GuideSection('Emergencies — do not wait', [
      'Vaginal bleeding, leaking fluid, severe belly pain or regular contractions before 37 weeks.',
      'Severe headache, blurred vision, sudden swelling, fits (seizures) or trouble breathing.',
      'Fever, or the baby moving much less than usual.',
      'For a newborn: fever, trouble breathing, bluish lips, not feeding or very sleepy.',
      'Call 911 or go to the nearest hospital right away. For a mental health crisis, call the NCMH hotline 1553.',
    ], tone: GuideTone.warning),
    GuideSection('Parent Community', [
      'Posts and comments are personal experiences from other parents, not medical advice.',
      'Information shared by other users is not checked by doctors. Ask your provider before acting on it.',
    ]),
    GuideSection('Limits of responsibility', [
      'We try to keep the content accurate and up to date, but medical guidance changes over time.',
      'The developers are not responsible for decisions made based on the app\'s content.',
      'By using the app, you agree to use the information as a guide and to seek professional care for medical concerns.',
    ]),
  ],
  sources: [
    'World Health Organization (WHO)',
    'Centers for Disease Control and Prevention (CDC)',
    'American College of Obstetricians and Gynecologists (ACOG)',
    'American Academy of Pediatrics (AAP)',
    'National Health Service (NHS)',
    'Department of Health (DOH) Philippines',
  ],
);