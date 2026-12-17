import '../models/content_models.dart';

/// Child Wellness (shown after birth instead of Mother's Wellness).
///
/// Content changes with the child's age group:
/// 0 = Infancy (0–12 months), 1 = Toddler (1–3 years), 2 = Early childhood (3–6 years).
/// Based on public guidance from WHO, UNICEF, AAP (HealthyChildren.org), CDC
/// and the Philippine DOH. General education, not a substitute for checkups.

const childWellnessIds = ['feeding', 'sleep', 'hygiene', 'health', 'safety', 'play'];

const childWellnessTitles = {
  'feeding': 'Feeding & Nutrition',
  'sleep': 'Sleep',
  'hygiene': 'Hygiene & Skin',
  'health': 'Checkups & Vaccines',
  'safety': 'Safety',
  'play': 'Play & Emotions',
};

const childGroupNames = ['Infancy (0–12 months)', 'Toddler (1–3 years)', 'Early childhood (3–6 years)'];
const childGroupShort = ['Infancy', 'Toddler', 'Early Child'];

/// 0, 1 or 2 from the child's age in months.
int childGroupOf(int months) => months < 12 ? 0 : (months < 36 ? 1 : 2);

GuideTopic childWellnessTopic(String id, int group) {
  final g = group.clamp(0, 2);
  switch (id) {
    case 'feeding':
      return _feeding(g);
    case 'sleep':
      return _sleep(g);
    case 'hygiene':
      return _hygiene(g);
    case 'health':
      return _health(g);
    case 'safety':
      return _safety(g);
    case 'play':
    default:
      return _play(g);
  }
}

GuideTopic _feeding(int g) => GuideTopic(
      id: 'feeding',
      title: 'Feeding & Nutrition',
      subtitle: childGroupNames[g],
      intro: const [
        'Breast milk is the best food for babies. WHO recommends breastfeeding only for the first 6 months, then adding safe solid foods while breastfeeding continues up to 2 years or beyond.',
        'Toddlers grow more slowly than babies, so their appetite gets smaller and changes day to day. Offer small, healthy meals and let them decide how much to eat.',
        'Young children need 3 meals and 1–2 healthy snacks a day. Good habits built now — water, fruits, vegetables — last a lifetime.',
      ][g],
      sections: [
        [
          const GuideSection('What to do now', [
            '0–6 months: breast milk only — no water, juice, honey or other food. Feed on demand, about 8–12 times a day for newborns.',
            'If using formula: prepare it exactly as the label says with safe, boiled water, and throw away leftovers after 1 hour.',
            'From 6 months: start soft, mashed foods 2–3 times a day (lugaw, mashed kalabasa, kamote, banana), then add more meals by 9–12 months.',
            'Add iron-rich foods early: mashed egg yolk, liver, fish, monggo, malunggay.',
            'Signs baby is getting enough: 6 or more wet diapers a day and steady weight gain.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Honey before 1 year (risk of infant botulism).',
            'Cow\'s milk as the main drink before 1 year.',
            'Salt, sugar, sweet drinks and juice.',
            'Whole nuts, whole grapes, popcorn and hard food — choking risk.',
            'Propping the bottle or putting baby to sleep with a bottle.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('What to do now', [
            'Offer 3 meals and 2 snacks of family food cut into small, soft pieces.',
            'Give a variety every day: rice or other grains, vegetables, fruit, and protein (fish, egg, chicken, beans).',
            'Breastfeeding can continue up to 2 years and beyond; whole milk can be given after 1 year (about 2 cups a day).',
            'Let your toddler feed themselves with fingers and a spoon, even if it gets messy.',
            'Offer a new food 8–15 times — picky eating is normal.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Sweet drinks, soft drinks and too much juice (no more than ½ cup of 100% juice a day).',
            'Junk food and instant noodles as regular meals.',
            'Forcing, bribing or punishing with food.',
            'Round, hard or sticky foods that can cause choking (whole grapes, hotdog rounds, nuts, hard candy).',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('What to do now', [
            'Use the "Pinggang Pinoy" idea: half the plate vegetables and fruit, a quarter rice or grains, a quarter protein.',
            'Offer water with meals and when thirsty; milk 2 cups a day.',
            'Give a healthy breakfast before school or play.',
            'Let your child help wash vegetables or set the table — they eat better when involved.',
            'Eat together as a family without TV or phones.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Sugary drinks, chips and sweets as daily snacks.',
            'Too much salty food (instant noodles, processed meat).',
            'Using food as a reward or punishment.',
          ], tone: GuideTone.avoid),
        ],
      ][g]
        ..add(const GuideSection('Check with the pediatrician if', [
          'Your child has food allergies or reactions (rash, swelling, vomiting) after eating.',
          'Weight is not going up, or your child often refuses to eat for days.',
          'Your child seems tired and pale — ask about iron and vitamin A supplements.',
        ], tone: GuideTone.warning)),
      sources: const [
        'WHO — Infant and young child feeding',
        'UNICEF — Feeding your baby and toddler',
        'AAP HealthyChildren.org — Nutrition',
        'DOH / FNRI Philippines — Pinggang Pinoy',
      ],
    );

GuideTopic _sleep(int g) => GuideTopic(
      id: 'sleep',
      title: 'Sleep',
      subtitle: childGroupNames[g],
      intro: const [
        'Babies need 12–17 hours of sleep a day (including naps). Safe sleep lowers the risk of Sudden Infant Death Syndrome (SIDS).',
        'Toddlers need 11–14 hours of sleep a day, including one nap. A regular bedtime routine helps them settle.',
        'Children 3–5 years need 10–13 hours, and 6-year-olds 9–12 hours, including any naps.',
      ][g],
      sections: [
        [
          const GuideSection('Safe sleep', [
            'Always put baby on their BACK to sleep — for naps and at night.',
            'Use a firm, flat mattress with a fitted sheet only.',
            'Keep pillows, blankets, bumpers and toys out of the crib.',
            'Share a room, not a bed, for at least the first 6 months.',
            'Keep the room smoke-free and not too warm.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Sleeping on a sofa or armchair with baby.',
            'Putting baby to sleep on the tummy or side.',
            'Covering baby\'s head or overdressing.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Good sleep habits', [
            'Keep the same bedtime and wake-up time every day.',
            'Use a short routine: bath, brush teeth, story, lights off.',
            'Put your toddler to bed drowsy but awake.',
            'Keep one afternoon nap; avoid naps too close to bedtime.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Screens (TV, phones, tablets) for 1 hour before bed.',
            'Sweets or sugary drinks in the evening.',
            'Bedtime bottles of milk or juice (they cause tooth decay).',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Good sleep habits', [
            'Keep a regular bedtime, even on weekends.',
            'Read a story or talk about the day to help your child relax.',
            'Keep the bedroom dark, quiet and cool.',
            'Plenty of outdoor play during the day helps children sleep better.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'TV, gadgets or games in the bedroom.',
            'Scary shows or videos before sleep.',
          ], tone: GuideTone.avoid),
        ],
      ][g]
        ..add(const GuideSection('Talk to the pediatrician if', [
          'Your child snores loudly or stops breathing for a moment while asleep.',
          'Your child is very sleepy during the day or has frequent night terrors.',
        ], tone: GuideTone.warning)),
      sources: const [
        'AAP — Safe sleep recommendations (2022)',
        'American Academy of Sleep Medicine — Sleep duration for children',
        'WHO — Guidelines on physical activity, sedentary behaviour and sleep for children under 5',
      ],
    );

GuideTopic _hygiene(int g) => GuideTopic(
      id: 'hygiene',
      title: 'Hygiene & Skin',
      subtitle: childGroupNames[g],
      intro: const [
        'Babies have soft, sensitive skin. Gentle cleaning and dry diapers keep it healthy.',
        'Toddlers can start learning simple habits like handwashing and toothbrushing with your help.',
        'Children 3–6 years can do most hygiene habits by themselves with reminders and supervision.',
      ][g],
      sections: [
        [
          const GuideSection('Daily care', [
            'Sponge bathe until the cord stump falls off, then bathe 2–3 times a week (or daily in hot weather) with lukewarm water.',
            'Keep the cord stump clean and dry; fold the diaper below it.',
            'Change diapers often and let the skin air-dry; use a zinc-oxide barrier cream for redness.',
            'Wipe the gums with a clean, damp cloth; brush the first tooth with a rice-grain amount of fluoride toothpaste.',
            'Cut nails straight across when baby is asleep.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Baby powder (can be breathed in), strong soaps and perfumed products.',
            'Cotton buds inside the ears or nose.',
            'Putting anything (alcohol, herbs, coins) on the cord stump unless your provider says so.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Daily care', [
            'Wash hands with soap before eating and after using the toilet or playing outside.',
            'Brush teeth twice a day with a rice-grain smear of fluoride toothpaste (up to age 3).',
            'Start toilet training when your toddler shows readiness (usually 18 months–3 years).',
            'Bathe daily or every other day; check skin for rashes and insect bites.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Sharing spoons or pre-chewing food (spreads germs that cause tooth decay).',
            'Punishing toilet accidents — they are normal while learning.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Daily care', [
            'Teach handwashing for 20 seconds — sing "Happy Birthday" twice.',
            'Brush teeth twice daily with a pea-sized amount of fluoride toothpaste (from age 3).',
            'Teach covering coughs and sneezes with the elbow.',
            'Take a bath daily and change into clean clothes; check hair for lice.',
            'Visit the dentist every 6 months.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Sharing towels, combs and toothbrushes.',
            'Letting your child swallow toothpaste.',
          ], tone: GuideTone.avoid),
        ],
      ][g]
        ..add(const GuideSection('Check with the pediatrician if', [
          'A rash spreads, blisters, oozes, or comes with fever.',
          'Redness, pus or a bad smell around the cord stump.',
          'White patches in the mouth that do not wipe off, or a diaper rash that lasts more than 3 days.',
        ], tone: GuideTone.warning)),
      sources: const [
        'WHO — Newborn care; Hand hygiene',
        'AAP HealthyChildren.org — Bathing, skin and dental care',
        'American Academy of Pediatric Dentistry — Fluoride toothpaste guidance',
      ],
    );

GuideTopic _health(int g) => GuideTopic(
      id: 'health',
      title: 'Checkups & Vaccines',
      subtitle: childGroupNames[g],
      intro: const [
        'Babies need many checkups in the first year to track growth and give vaccines on time. Bring your Mother and Child Book to every visit.',
        'Toddlers still need regular checkups for growth, development, vision and teeth, plus booster vaccines.',
        'Children 3–6 years should have a yearly checkup, dental visits every 6 months, and the vaccines needed before school.',
      ][g],
      sections: [
        [
          const GuideSection('Checkups', [
            'Newborn checkup within the first week, then at about 1, 2, 4, 6, 9 and 12 months.',
            'Newborn screening (heel prick) and hearing test soon after birth.',
            'Each visit: weight, length, head size, development and feeding questions.',
          ], tone: GuideTone.doThis),
          const GuideSection('Vaccines (DOH National Immunization Program)', [
            'At birth: BCG and Hepatitis B.',
            '6, 10 and 14 weeks: Pentavalent (DPT-HepB-Hib), Oral Polio, and PCV.',
            '14 weeks: Inactivated Polio (IPV).',
            '9 months: Measles-Rubella (MR).',
            'Ask your health center about other vaccines like rotavirus, flu and Japanese encephalitis.',
          ], tone: GuideTone.product),
        ],
        [
          const GuideSection('Checkups', [
            'Checkups at about 12, 15, 18, 24 and 30 months.',
            'Development screening and growth checks at each visit.',
            'First dental visit by age 1, then every 6 months.',
            'Vitamin A and deworming as given by your health center.',
          ], tone: GuideTone.doThis),
          const GuideSection('Vaccines', [
            '12 months: second dose of Measles-Rubella (MR) per DOH schedule.',
            'Catch up on any missed doses — it is never too late to ask.',
            'Yearly flu vaccine is recommended from 6 months.',
          ], tone: GuideTone.product),
        ],
        [
          const GuideSection('Checkups', [
            'Yearly well-child checkup with height, weight, vision and hearing tests.',
            'Dental checkup every 6 months.',
            'Deworming and vitamin A as advised by your health center.',
          ], tone: GuideTone.doThis),
          const GuideSection('Vaccines', [
            'School-entry boosters (for example MR and Td) as scheduled by DOH and the school.',
            'Yearly flu vaccine.',
            'Keep the vaccine record — schools ask for it.',
          ], tone: GuideTone.product),
        ],
      ][g]
        ..add(const GuideSection('Go to the hospital right away if', [
          'A baby under 3 months has a fever of 38°C or higher.',
          'Fast or hard breathing, bluish lips, or chest pulling in.',
          'Seizures, very sleepy or hard to wake, or not drinking at all.',
          'Many loose stools or vomiting with fewer wet diapers (dehydration).',
        ], tone: GuideTone.warning)),
      sources: const [
        'DOH Philippines — Expanded / National Immunization Program schedule',
        'WHO — Recommended routine immunizations for children',
        'AAP — Bright Futures well-child visit schedule',
      ],
    );

GuideTopic _safety(int g) => GuideTopic(
      id: 'safety',
      title: 'Safety',
      subtitle: childGroupNames[g],
      intro: const [
        'Babies can roll, grab and put things in their mouth sooner than you expect. A few habits prevent most injuries.',
        'Toddlers walk, climb and explore everything. Most injuries at this age happen at home — child-proofing is key.',
        'Children 3–6 years are more independent. Teach safety rules and keep watching them, especially near water and roads.',
      ][g],
      sections: [
        [
          const GuideSection('Keep baby safe', [
            'Never leave baby alone on a bed, sofa or changing table.',
            'Use a rear-facing car seat in the back seat.',
            'Keep small objects, coins, batteries and plastic bags out of reach.',
            'Never shake a baby. If you feel overwhelmed, put baby safely in the crib and take a break.',
            'Keep hot drinks away when holding baby.',
          ], tone: GuideTone.doThis),
        ],
        [
          const GuideSection('Child-proof your home', [
            'Put medicines, cleaning products and kerosene in locked or high cabinets.',
            'Cover electrical outlets; tie up curtain and blind cords.',
            'Use gates on stairs and window guards.',
            'Never leave a toddler alone near water — buckets, drums, tubs and pools. Drowning can happen in a few centimeters of water.',
            'Turn pot handles inward when cooking.',
          ], tone: GuideTone.doThis),
        ],
        [
          const GuideSection('Teach safety rules', [
            'Hold hands when crossing the road and look both ways.',
            'Wear a helmet when riding a bike.',
            'Learn their full name, parent\'s name and phone number.',
            'Never go with strangers; tell a parent if someone makes them uncomfortable.',
            'Always swim with an adult watching.',
          ], tone: GuideTone.doThis),
        ],
      ][g]
        ..add(const GuideSection('Emergency', [
          'Save emergency numbers on your phone: 911 and your nearest hospital.',
          'For poisoning, call 911 and bring the product container to the hospital.',
          'Consider learning infant and child first aid and CPR (Philippine Red Cross).',
        ], tone: GuideTone.warning)),
      sources: const [
        'WHO — Child injury prevention',
        'AAP HealthyChildren.org — Safety and prevention',
        'CDC — Child safety and injury prevention',
        'Philippine Red Cross — First aid training',
      ],
    );

GuideTopic _play(int g) => GuideTopic(
      id: 'play',
      title: 'Play & Emotions',
      subtitle: childGroupNames[g],
      intro: const [
        'Talking, singing, cuddling and playing help your baby\'s brain grow. Responding to crying builds trust.',
        'Toddlers learn by exploring and copying you. Big feelings and tantrums are normal as they learn to manage emotions.',
        'Young children learn through pretend play, games and friends. They need help naming feelings and solving problems.',
      ][g],
      sections: [
        [
          const GuideSection('Ideas for today', [
            'Talk and sing to your baby during feeding, bathing and diaper changes.',
            'Give tummy time every day while baby is awake and watched.',
            'Play peek-a-boo and show colorful pictures.',
            'Read simple picture books from birth.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Screen time before 18 months (except video calls with family).',
            'Leaving baby to cry for long periods without comfort.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Ideas for today', [
            'Read together every day and let your toddler point to pictures.',
            'Play with blocks, balls, cups and simple puzzles.',
            'Name feelings: "You are sad because the toy fell."',
            'Give simple choices: "Red shirt or blue shirt?"',
            'Praise effort and good behavior right away.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'Spanking, shouting or shaming — calm, consistent limits work better.',
            'Using gadgets to keep your toddler quiet; under 2 years, avoid screens except video calls; 2 years and up, no more than 1 hour a day of good programs watched together.',
          ], tone: GuideTone.avoid),
        ],
        [
          const GuideSection('Ideas for today', [
            'Play pretend, draw, sing and dance together.',
            'Let your child play outside for at least 1 hour a day (WHO: 3 hours of activity for ages 3–4).',
            'Teach turn-taking and sharing with simple games.',
            'Talk about feelings and ways to calm down (deep breaths, a hug, a quiet corner).',
            'Give simple chores and praise their help.',
          ], tone: GuideTone.doThis),
          const GuideSection('Avoid', [
            'More than 1 hour of screen time a day; no screens during meals or before bed.',
            'Comparing your child with other children.',
          ], tone: GuideTone.avoid),
        ],
      ][g]
        ..add(const GuideSection('Talk to the pediatrician if your child', [
          'Does not make eye contact, smile or respond to their name.',
          'Loses skills (words, play) they already had.',
          'Has very frequent, long or violent tantrums, or seems very withdrawn.',
        ], tone: GuideTone.warning)),
      sources: const [
        'CDC — Learn the Signs. Act Early.; Positive parenting tips',
        'WHO — Physical activity, sedentary behaviour and sleep for children under 5 (2019)',
        'AAP — Media and children; Discipline guidance',
        'UNICEF — Early childhood development',
      ],
    );