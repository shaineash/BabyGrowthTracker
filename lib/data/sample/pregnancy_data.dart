import '../models/content_models.dart';

/// Key pregnancy weeks. The tracker shows the closest week at or below the selected week.
const pregnancyWeeks = <PregnancyWeek>[
  PregnancyWeek(week: 1, size: 'Too small to see yet', stage: 'getting started',
      baby: 'Pregnancy is counted from the first day of your last period, so conception usually happens around week 2.',
      mom: 'You may not notice any changes yet.',
      tip: 'Start a prenatal vitamin with folic acid if your provider advises.'),
  PregnancyWeek(week: 4, size: 'About the size of a poppy seed', stage: 'implantation',
      baby: 'The embryo settles into the uterus and the placenta begins to form.',
      mom: 'A missed period is often the first sign.',
      tip: 'Take a pregnancy test and book your first checkup.'),
  PregnancyWeek(week: 8, size: 'About the size of a raspberry', stage: 'tiny fingers form',
      baby: 'Fingers and toes are forming, and the heart beats steadily.',
      mom: 'Nausea, tiredness and tender breasts are common.',
      tip: 'Eat small, frequent meals if you feel nauseous.'),
  PregnancyWeek(week: 12, size: 'About the size of a lime', stage: 'reflexes develop',
      baby: 'Reflexes are developing; baby can open and close tiny fingers.',
      mom: 'Morning sickness often starts to ease.',
      tip: 'Ask your provider about first-trimester screening.'),
  PregnancyWeek(week: 16, size: 'About the size of an avocado', stage: 'muscles strengthen',
      baby: 'Muscles are getting stronger and baby makes small movements.',
      mom: 'Many mothers feel their energy return.',
      tip: 'Keep taking prenatal vitamins as advised.'),
  PregnancyWeek(week: 20, size: 'About the size of a banana', stage: 'baby can hear',
      baby: 'Baby can hear sounds, and you may feel the first kicks.',
      mom: 'Your bump is becoming more visible.',
      tip: 'The mid-pregnancy ultrasound is usually around now.'),
  PregnancyWeek(week: 24, size: 'About the size of an ear of corn', stage: 'lungs developing',
      baby: 'The lungs are developing and baby has regular sleep cycles.',
      mom: 'Backaches and leg cramps may begin.',
      tip: 'Ask about glucose screening, usually between weeks 24 and 28.'),
  PregnancyWeek(week: 28, size: 'About the size of an eggplant', stage: 'eyes open',
      baby: 'Eyes can open and close, and baby is gaining fat.',
      mom: 'Shortness of breath and heartburn are common.',
      tip: 'Ask your provider how to keep track of baby’s movements.'),
  PregnancyWeek(week: 32, size: 'About the size of a squash', stage: 'practicing breathing',
      baby: 'Bones are hardening and baby practices breathing movements.',
      mom: 'Practice (Braxton Hicks) contractions may start.',
      tip: 'Start packing your hospital bag.'),
  PregnancyWeek(week: 36, size: 'About the size of a papaya', stage: 'getting into position',
      baby: 'Baby is settling into a head-down position for birth.',
      mom: 'You may feel more pressure low in the pelvis.',
      tip: 'Checkups usually become weekly from about now.'),
  PregnancyWeek(week: 40, size: 'About the size of a watermelon', stage: 'full term',
      baby: 'Full term — baby is ready to meet you!',
      mom: 'Watch for signs of labor and stay close to home.',
      tip: 'Call your provider when contractions become regular.'),
];

PregnancyWeek weekInfo(int week) {
  var result = pregnancyWeeks.first;
  for (final w in pregnancyWeeks) {
    if (w.week <= week) result = w;
  }
  return result;
}

/// Child development stages from infancy to early childhood (0–6 years).
const devStages = <DevStage>[
  DevStage(
    name: 'Infancy',
    shortName: 'Infancy',
    age: '0–12 months',
    info: 'Babies learn to smile, roll over, sit and babble this year. Your voice and touch help them feel safe.',
    milestones: ['Holds head up steadily', 'Rolls over and sits with support', 'Babbles and responds to name', 'Crawls or pulls up to stand'],
    activities: ['Tummy time a few times a day', 'Talk and sing during daily care', 'Look at picture books together'],
    nutrition: ['Breast milk alone for about the first 6 months', 'Start solid foods at about 6 months, one new food at a time', 'No honey before age 1'],
    tips: ['Respond to cries promptly — it builds trust.', 'Keep regular checkup and vaccine visits.'],
    fatherActivities: ['Talk to the baby during daily care', 'Respond gently to the baby’s needs', 'Supervised tummy time and play', 'Daily skin-to-skin or cuddle time', 'Learn about developmental milestones'],
  ),
  DevStage(
    name: 'Toddlerhood',
    shortName: 'Toddler',
    age: '1–3 years',
    info: 'Toddlers start walking, talking and exploring. They learn by copying you.',
    milestones: ['Walks on their own', 'Says simple words, then short phrases', 'Feeds self with a spoon', 'Plays alongside other children'],
    activities: ['Stack blocks and sort shapes', 'Name objects on walks', 'Simple songs with actions'],
    nutrition: ['Family meals cut into small pieces', 'Fruits and vegetables every day', 'Limit sugary drinks and snacks'],
    tips: ['Keep routines predictable.', 'Childproof cabinets, stairs and outlets.'],
    fatherActivities: ['Read simple books together', 'Encourage safe exploration outdoors', 'Teach simple routines like tidying toys', 'Name objects to support language', 'Join in pretend play'],
  ),
  DevStage(
    name: 'Early Childhood',
    shortName: 'Early child',
    age: '3–6 years',
    info: 'Children ask lots of questions, make friends and build independence.',
    milestones: ['Runs, jumps and climbs with confidence', 'Speaks in full sentences', 'Takes turns and shares', 'Dresses with little help'],
    activities: ['Drawing and pretend play', 'Counting and letter games', 'Small chores like setting the table'],
    nutrition: ['Healthy snacks like fruit and boiled eggs', 'Water as the main drink', 'Eat together at the table'],
    tips: ['Praise effort, not just results.', 'Name feelings to build emotional skills.'],
    fatherActivities: ['Do learning activities together', 'Encourage drawing and creativity', 'Teach simple responsibilities', 'Talk about feelings', 'Spend one-on-one time each week'],
  ),
];
