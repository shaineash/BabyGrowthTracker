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
  for (final list in [momCareGuides, postpartumGuides, babyCareGuides, toddlerCareGuides, childCareGuides, supportGuides, newbornGuides, learnGuides, infoPages]) {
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

/// Sign up / Profile → Terms of Use.
const termsTopic = GuideTopic(
  id: 'terms',
  title: 'Terms of Use',
  subtitle: 'Please read before creating an account',
  intro:
      'These Terms explain the rules for using Baby Growth Tracker. By creating an account, you agree to them. '
      'If you do not agree, please do not use the app.',
  sections: [
    GuideSection('1. What the app is for', [
      'Baby Growth Tracker is a free educational app for mothers and fathers, from pregnancy until the child is about 6 years old.',
      'It gives general health and parenting information, checklists, reminders, a growth tracker and a parent community.',
      'It is NOT a medical service. It does not diagnose, treat or replace a doctor, midwife, nurse or pediatrician.',
    ]),
    GuideSection('2. Who can use it', [
      'You must be at least 18 years old, or have the consent of a parent or guardian.',
      'You create the account for yourself as a parent or parent-to-be. One email address can only be used for one account.',
    ]),
    GuideSection('3. Your account', [
      'Give true and current information when you sign up.',
      'Keep your password private. You are responsible for what happens in your account.',
      'Tell us right away if you think someone else used your account, and change your password.',
      'You can delete your account anytime in Profile → Delete Profile.',
    ]),
    GuideSection('4. Health information', [
      'All content is general information based on public guidance from the WHO, CDC, ACOG, AAP, NHS and the Philippine Department of Health.',
      'Growth, BMI and milestone results are screening estimates only. Always confirm with your child\'s pediatrician.',
      'In an emergency, call 911 or go to the nearest hospital. Do not wait for the app.',
    ], tone: GuideTone.warning),
    GuideSection('5. Parent Community rules', [
      'Be kind and respectful. No bullying, hate speech, threats or harassment.',
      'Do not post private information about other people, including photos or names of other people\'s children.',
      'Do not post false medical claims, advertisements, scams or illegal content.',
      'Posts are personal experiences, not medical advice.',
      'We may remove posts or accounts that break these rules.',
    ]),
    GuideSection('6. Your content', [
      'You own what you post. By posting, you allow other app users to see it inside the app.',
      'When you delete a post, comment or your account, it is removed from the app.',
    ]),
    GuideSection('7. Limits of responsibility', [
      'The app is provided "as is". We try to keep it accurate and available, but we cannot promise it will always be error-free.',
      'The developers are not responsible for decisions made based only on the app\'s content.',
    ]),
    GuideSection('8. Changes and contact', [
      'We may update these Terms. Big changes will be announced in the app.',
      'These Terms follow the laws of the Republic of the Philippines.',
      'Questions? Contact the developer through the app\'s project page.',
    ]),
  ],
  sources: [
    'Republic Act No. 10173 — Data Privacy Act of 2012 (Philippines)',
    'Republic Act No. 10175 — Cybercrime Prevention Act of 2012 (Philippines)',
    'World Health Organization (WHO); Department of Health (DOH) Philippines',
  ],
);

/// Sign up / Profile → Privacy Policy.
const privacyTopic = GuideTopic(
  id: 'privacy',
  title: 'Privacy Policy',
  subtitle: 'How your information is collected and protected',
  intro:
      'Your privacy matters. This policy explains what information Baby Growth Tracker collects, why, and your rights '
      'under the Philippine Data Privacy Act of 2012 (Republic Act No. 10173).',
  sections: [
    GuideSection('Information we collect', [
      'Account details: first, middle and last name, email address and password (the password is handled by Firebase Authentication and never stored in readable form).',
      'Profile details you enter: role (Mother or Father), profile photo, pregnancy week, due date, last menstrual period, baby\'s name, birth date and sex.',
      'Health details you choose to enter: health conditions in Healthy Lifestyle, and your child\'s weight and height records.',
      'App activity: checklists, bookmarks, reminders, settings, and your Parent Community posts, comments and reactions.',
    ]),
    GuideSection('Why we use it', [
      'To show content that fits your pregnancy week or your child\'s age.',
      'To save your progress so it is there when you log in again.',
      'To link a Father\'s account to the Mother\'s account when both agree.',
      'To run the Parent Community and send you notifications about reactions and replies.',
      'We do NOT sell your information and do NOT use it for advertising.',
    ]),
    GuideSection('Who can see it', [
      'Only you can see your profile, health details and progress.',
      'A linked Father can see the Mother\'s pregnancy week, due date, baby details, health-condition choices and daily care progress — nothing else.',
      'Community posts and comments are visible to all app users, with your short name and role (Mom or Dad).',
    ]),
    GuideSection('How it is stored and protected', [
      'Data is stored in Google Firebase (Authentication and Cloud Firestore), which encrypts data in transit and at rest.',
      'Security rules allow each user to read and change only their own information.',
      'Data may be stored on Google servers outside the Philippines.',
    ]),
    GuideSection('Your rights (Data Privacy Act)', [
      'Be informed about how your data is used.',
      'Access and correct your information anytime in Profile → Edit Profile.',
      'Object to processing or withdraw consent by deleting your account.',
      'Erasure: Profile → Delete Profile permanently removes your account, profile, progress, posts, comments, notifications and family link.',
      'File a complaint with the National Privacy Commission (privacy.gov.ph) if you think your rights were violated.',
    ], tone: GuideTone.doThis),
    GuideSection('Children\'s information', [
      'The app is used by parents. Information about a child (name, birth date, growth) is entered and controlled by the parent.',
      'Please do not post your child\'s full name, photos or location in the Parent Community.',
    ], tone: GuideTone.warning),
    GuideSection('How long we keep it', [
      'We keep your information while your account is active.',
      'When you delete your account, your information is deleted from the app\'s database.',
    ]),
  ],
  sources: [
    'Republic Act No. 10173 — Data Privacy Act of 2012 and its Implementing Rules and Regulations',
    'National Privacy Commission (NPC) Philippines — privacy.gov.ph',
    'Google Firebase — Privacy and Security documentation',
  ],
);

/// "Taking Care of Mom" after the baby is born (postpartum self-care).
/// Based on WHO postnatal care recommendations (2022), ACOG, NHS and DOH.
const postpartumGuides = <GuideArticle>[
  GuideArticle(id: 'pp-recovery', kind: ArticleKind.momCare, title: 'Healing After Birth', subtitle: 'The first 6 weeks',
      intro: 'Your body needs about 6 weeks or more to heal after giving birth, whether you had a vaginal birth or a cesarean section.',
      tips: [
        'Bleeding (lochia) is heavy at first, then becomes lighter and pinkish to white over 4–6 weeks. Use pads, not tampons.',
        'For stitches or tears: keep the area clean, rinse with warm water after using the toilet, and pat dry.',
        'After a C-section: keep the wound clean and dry, support your belly when coughing, and avoid lifting anything heavier than your baby.',
        'Walk a little every day to help healing and prevent blood clots.',
      ],
      reminder: 'Soaking a pad in an hour, large clots, or a bad-smelling discharge needs a call to your provider right away.'),
  GuideArticle(id: 'pp-checkups', kind: ArticleKind.momCare, title: 'Postnatal Checkups', subtitle: 'Care for you, not just baby',
      intro: 'WHO recommends at least four postnatal checkups for mother and baby: within 24 hours, on day 2–3, on day 7–14, and at 6 weeks after birth.',
      tips: [
        'Your provider checks bleeding, blood pressure, wound healing, breasts, mood and family planning.',
        'Bring your Mother and Child Book and a list of questions.',
        'Ask about iron and folic acid — many mothers continue them for 3 months after birth.',
        'Tell your provider about pain, fever, leaking urine or sadness, even if it feels small.',
      ],
      reminder: 'Your 6-week checkup is important even if you feel well.'),
  GuideArticle(id: 'pp-breastcare', kind: ArticleKind.momCare, title: 'Breast Care', subtitle: 'Comfortable breastfeeding',
      intro: 'Breastfeeding should not hurt for long. A good latch prevents most problems.',
      tips: [
        'Sore nipples: check the latch — baby\'s mouth should cover much of the areola, not just the nipple.',
        'Let a few drops of breast milk dry on the nipples after feeding.',
        'Full, hard breasts (engorgement): feed often, use a warm compress before and a cool compress after feeding.',
        'Wear a comfortable, supportive bra without underwire.',
      ],
      reminder: 'A painful red area on the breast with fever (mastitis) needs a provider — keep breastfeeding while you get help.'),
  GuideArticle(id: 'pp-nutrition', kind: ArticleKind.momCare, title: 'Eating Well After Birth', subtitle: 'Food for healing and breastfeeding',
      intro: 'Healthy meals help you heal and keep your energy up. Breastfeeding mothers need about 330–400 extra calories a day.',
      tips: [
        'Eat a variety: rice or grains, vegetables (malunggay, kangkong), fruits, fish, eggs, beans and lean meat.',
        'Drink a glass of water each time you breastfeed.',
        'Use iodized salt, and eat iron-rich foods to rebuild blood lost at birth.',
        'Keep easy snacks nearby: fruit, boiled eggs, nuts, whole-grain crackers.',
      ],
      reminder: 'Limit coffee to about 2 cups a day and avoid alcohol while breastfeeding.'),
  GuideArticle(id: 'pp-rest', kind: ArticleKind.momCare, title: 'Rest and Sleep', subtitle: 'When baby wakes at night',
      intro: 'Newborns wake often, so tiredness is normal. Rest is part of your recovery.',
      tips: [
        'Sleep or rest when your baby sleeps.',
        'Let your partner or family help with diaper changes, burping and chores.',
        'Limit visitors in the first weeks if you feel tired.',
        'Keep night feedings calm and dim so you both fall back asleep faster.',
      ],
      reminder: 'Never sleep with baby on a sofa or armchair — put baby back in the crib if you feel sleepy.'),
  GuideArticle(id: 'pp-emotional', kind: ArticleKind.momCare, title: 'Your Feelings After Birth', subtitle: 'Baby blues and postpartum depression',
      intro: 'Up to 8 in 10 mothers get the "baby blues" — crying, worry and mood swings in the first 2 weeks. If these feelings last longer or get worse, it may be postpartum depression, which is common and treatable.',
      tips: [
        'Talk about your feelings with your partner, family or a friend.',
        'Accept help and take short breaks for yourself.',
        'Get some sunlight and gentle exercise.',
        'Signs to get help: sadness or anxiety for more than 2 weeks, not enjoying anything, trouble bonding with baby, or thoughts of harming yourself or the baby.',
      ],
      reminder: 'Need someone to talk to now? Call the NCMH Crisis Hotline 1553, or 911 in an emergency.'),
  GuideArticle(id: 'pp-body', kind: ArticleKind.momCare, title: 'Body Changes and Exercise', subtitle: 'Getting active again',
      intro: 'Your belly, breasts, skin and hair keep changing for months after birth. Be patient with your body.',
      tips: [
        'Start pelvic floor (Kegel) exercises soon after birth to help with leaking urine.',
        'Begin gentle walking when you feel ready; most mothers can return to regular exercise after the 6-week checkup.',
        'Hair shedding around 3–4 months after birth is normal and temporary.',
        'Aim for 150 minutes of moderate activity a week when your provider says it is safe.',
      ],
      reminder: 'After a C-section, ask your provider before doing sit-ups or lifting heavy things.'),
  GuideArticle(id: 'pp-family', kind: ArticleKind.momCare, title: 'Family Planning', subtitle: 'Spacing your next pregnancy',
      intro: 'You can get pregnant again before your period returns. WHO advises waiting at least 2 years after a birth before the next pregnancy for the health of mother and baby.',
      tips: [
        'Talk with your provider about family planning at your postnatal checkup.',
        'Many methods are safe while breastfeeding.',
        'Free family planning services are available at health centers.',
      ],
      reminder: 'Exclusive breastfeeding only prevents pregnancy in specific conditions (LAM) — ask your provider.'),
  GuideArticle(id: 'pp-warning', kind: ArticleKind.momCare, title: 'Warning Signs After Birth', subtitle: 'When to get help right away',
      intro: 'Most mothers recover well, but some problems after birth are emergencies.',
      tips: [
        'Heavy bleeding (soaking a pad in an hour) or large clots.',
        'Fever, chills, or bad-smelling discharge.',
        'Severe headache, blurred vision, or high blood pressure.',
        'Chest pain, trouble breathing, or a painful, swollen leg.',
        'Thoughts of harming yourself or your baby.',
      ],
      reminder: 'Go to the nearest hospital or call 911 if you have any of these signs.'),
];

/// "Learn How to Care for Your Baby" — Toddler (1–3 years).
const toddlerCareGuides = <GuideArticle>[
  GuideArticle(id: 'td-food', kind: ArticleKind.babyCare, title: 'Family Foods', subtitle: 'From mashed food to family meals',
      intro: 'From 1 year, toddlers can eat the same healthy food as the family, cut small and soft.',
      tips: ['Offer 3 meals and 2 healthy snacks a day.', 'Let your toddler feed themselves with fingers and a spoon.', 'Serve water instead of sweet drinks.'],
      reminder: 'Cut grapes, hotdogs and round foods lengthwise to prevent choking.'),
  GuideArticle(id: 'td-toilet', kind: ArticleKind.babyCare, title: 'Toilet Training', subtitle: 'When and how to start',
      intro: 'Most children are ready between 18 months and 3 years. Signs: staying dry for 2 hours, telling you when the diaper is wet, interest in the toilet.',
      tips: ['Use a potty or toilet seat at regular times (after meals, before bath).', 'Praise every try, even without success.', 'Dress your toddler in clothes that are easy to remove.'],
      reminder: 'Accidents are normal — never punish them.'),
  GuideArticle(id: 'td-teeth', kind: ArticleKind.babyCare, title: 'Teeth Care', subtitle: 'Healthy first teeth',
      intro: 'Baby teeth hold space for adult teeth and help with eating and speaking.',
      tips: ['Brush twice a day with a rice-grain smear of fluoride toothpaste.', 'Avoid bedtime bottles of milk or juice.', 'Visit the dentist by age 1, then every 6 months.'],
      reminder: 'White or brown spots on teeth can be early tooth decay — see a dentist.'),
  GuideArticle(id: 'td-tantrums', kind: ArticleKind.babyCare, title: 'Tantrums', subtitle: 'Staying calm together',
      intro: 'Tantrums are a normal part of learning to handle big feelings.',
      tips: ['Stay calm and keep your toddler safe.', 'Name the feeling: "You are angry because we have to go home."', 'Praise calm behavior and offer simple choices to prevent tantrums.'],
      reminder: 'Never hit or shake a child. If you feel overwhelmed, take a short break while your child is safe.'),
  GuideArticle(id: 'td-sleep', kind: ArticleKind.babyCare, title: 'Sleep Routines', subtitle: '11–14 hours a day',
      intro: 'A regular bedtime routine helps toddlers fall asleep more easily.',
      tips: ['Keep the same bedtime every night.', 'Use a short routine: bath, brush teeth, story, lights off.', 'Avoid screens 1 hour before bed.'],
      reminder: 'Loud snoring or pauses in breathing during sleep should be checked by a doctor.'),
  GuideArticle(id: 'td-talk', kind: ArticleKind.babyCare, title: 'Talking and Reading', subtitle: 'Building language',
      intro: 'Toddlers learn words by hearing you talk, sing and read every day.',
      tips: ['Read picture books together daily.', 'Describe what you are doing: "I am washing the plate."', 'Answer your toddler\'s sounds and words as if having a conversation.'],
      reminder: 'Talk to the pediatrician if your child has fewer than 6 words at 18 months or no 2-word phrases by 2 years.'),
  GuideArticle(id: 'td-safety', kind: ArticleKind.babyCare, title: 'Child-proofing', subtitle: 'A safe home for explorers',
      intro: 'Toddlers climb and explore everything, so most injuries happen at home.',
      tips: ['Lock away medicines, cleaning products and kerosene.', 'Cover outlets and secure heavy furniture to the wall.', 'Never leave a toddler alone near water, even a bucket.'],
      reminder: 'Keep emergency numbers (911 and your nearest hospital) on your phone.'),
];

/// "Learn How to Care for Your Baby" — Early childhood (3–6 years).
const childCareGuides = <GuideArticle>[
  GuideArticle(id: 'ec-eating', kind: ArticleKind.babyCare, title: 'Healthy Eating', subtitle: 'Building good food habits',
      intro: 'Young children copy what the family eats. Healthy habits now last a lifetime.',
      tips: ['Follow Pinggang Pinoy: half vegetables and fruit, a quarter rice, a quarter protein.', 'Give a healthy breakfast and baon.', 'Offer water and milk instead of soft drinks.'],
      reminder: 'Limit junk food, sweets and instant noodles.'),
  GuideArticle(id: 'ec-hygiene', kind: ArticleKind.babyCare, title: 'Hygiene Habits', subtitle: 'Doing it on their own',
      intro: 'At this age children can learn to wash hands, brush teeth and bathe with your help.',
      tips: ['Teach handwashing with soap for 20 seconds.', 'Brush twice a day with a pea-sized amount of fluoride toothpaste.', 'Teach covering coughs and sneezes with the elbow.'],
      reminder: 'Visit the dentist every 6 months.'),
  GuideArticle(id: 'ec-screens', kind: ArticleKind.babyCare, title: 'Screen Time', subtitle: 'Healthy use of gadgets',
      intro: 'WHO advises no more than 1 hour of screen time a day for children 2–4 years — less is better.',
      tips: ['Choose good-quality programs and watch together.', 'No screens during meals or 1 hour before bed.', 'Replace screen time with outdoor play and reading.'],
      reminder: 'Keep gadgets out of the bedroom.'),
  GuideArticle(id: 'ec-school', kind: ArticleKind.babyCare, title: 'Getting Ready for School', subtitle: 'Kinder readiness',
      intro: 'School readiness is more than knowing letters — it includes independence and getting along with others.',
      tips: ['Practice dressing, using the toilet and eating alone.', 'Read together and play counting and color games.', 'Teach sharing, taking turns and following simple rules.'],
      reminder: 'Complete school-entry checkups and vaccines on time.'),
  GuideArticle(id: 'ec-emotions', kind: ArticleKind.babyCare, title: 'Feelings and Discipline', subtitle: 'Positive parenting',
      intro: 'Children behave better with clear rules, praise and calm, consistent consequences.',
      tips: ['Praise good behavior right away and specifically.', 'Use simple house rules and explain why.', 'Use time-outs or loss of a privilege instead of spanking.'],
      reminder: 'Talk to the pediatrician if your child is often very aggressive, fearful or withdrawn.'),
  GuideArticle(id: 'ec-active', kind: ArticleKind.babyCare, title: 'Active Play', subtitle: 'Moving every day',
      intro: 'WHO recommends at least 3 hours of physical activity a day for children 3–4 years, including 1 hour of energetic play.',
      tips: ['Play outdoors: running, jumping, ball games, bike riding.', 'Join your child — active parents raise active kids.', 'Make sure your child sleeps 10–13 hours.'],
      reminder: 'Always use a helmet for biking and stay close near roads and water.'),
  GuideArticle(id: 'ec-safety', kind: ArticleKind.babyCare, title: 'Safety Rules', subtitle: 'Teaching your child to stay safe',
      intro: 'Children 3–6 years can start learning simple safety rules.',
      tips: ['Teach their full name, parent\'s name and phone number.', 'Hold hands crossing the street and look both ways.', 'Never go with strangers; tell a parent if someone makes them uncomfortable.'],
      reminder: 'Always watch children around water — they can drown quickly and silently.'),
];

/// Baby Care guides by age group: 0 infancy, 1 toddler, 2 early childhood.
const babyCareByGroup = [babyCareGuides, toddlerCareGuides, childCareGuides];