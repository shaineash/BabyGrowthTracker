import '../models/content_models.dart';

/// Mother's daily maternal care checklist.
const momDailyCare = [
  'Drink water regularly',
  'Eat balanced meals',
  'Get enough rest',
  'Follow prenatal care advice',
  'Practice good hygiene',
];

/// Father's "Today's Dad Checklist".
const dadDailyTasks = [
  'Ask Mom how she is feeling',
  'Help prepare a meal',
  'Help with household chores',
  'Check upcoming appointments',
  'Spend quality time with Mom',
  'Learn something about baby care',
  'Help prepare baby essentials',
];

/// Father's "Preparing for Our Baby" checklist.
const babyPrepCategories = <PrepCategory>[
  PrepCategory('Baby Essentials', ['Baby clothes', 'Diapers', 'Baby wipes', 'Towels', 'Baby care supplies']),
  PrepCategory('Sleeping Area', ['Prepare a safe sleeping space', 'Clean, fitted crib sheet', 'Organize baby essentials nearby']),
  PrepCategory('Hospital Preparation', ['Mom’s essential items', 'Baby’s going-home clothes', 'Important documents', 'Hospital contact details', 'Transportation plan']),
  PrepCategory('Learning Preparation', ['Learn how to change diapers', 'Learn how to safely hold a newborn', 'Learn newborn bathing basics', 'Learn how to support feeding', 'Learn baby safety']),
];

/// Sample reminders (dates are relative to today so they always look upcoming).
List<Reminder> motherReminders() {
  final now = DateTime.now();
  return [
    Reminder(title: 'Prenatal checkup', date: now.add(const Duration(days: 2)), detail: '9:00 AM'),
    Reminder(title: 'Ultrasound appointment', date: now.add(const Duration(days: 9)), detail: '10:30 AM'),
    Reminder(title: 'Glucose screening', date: now.add(const Duration(days: 16)), detail: '8:00 AM'),
  ];
}

List<Reminder> fatherReminders(DateTime dueDate) {
  final now = DateTime.now();
  return [
    Reminder(title: 'Prenatal checkup with Mom', date: now.add(const Duration(days: 2)), detail: '9:00 AM'),
    Reminder(title: 'Ultrasound appointment', date: now.add(const Duration(days: 9)), detail: '10:30 AM'),
    Reminder(title: 'Assemble the crib', date: now.add(const Duration(days: 10)), detail: 'Baby preparation task'),
    Reminder(title: 'Estimated due date', date: dueDate, detail: 'Get the hospital bag ready'),
  ];
}

const motherNotifications = <AppNotification>[
  AppNotification(id: 'm1', title: 'Prenatal checkup soon', description: 'Your appointment is at 9:00 AM. Bring your records and questions.', when: 'Today · 8:00 AM', setting: 'Prenatal appointments'),
  AppNotification(id: 'm2', title: 'Weekly update', description: 'See what your baby is doing this week in Growth.', when: 'Today · 7:00 AM', setting: 'Pregnancy week updates'),
  AppNotification(id: 'm3', title: 'Hydration reminder', description: 'Have you had a glass of water this hour?', when: 'Today · 10:00 AM', setting: 'Healthy habit reminders'),
  AppNotification(id: 'm4', title: 'Healthy habit', description: 'Check off today’s maternal care checklist.', when: 'Yesterday · 6:00 PM', setting: 'Daily maternal care'),
];

const fatherNotifications = <AppNotification>[
  AppNotification(id: 'f1', title: 'Prenatal checkup soon', description: 'Plan to go with Mom to her 9:00 AM appointment.', when: 'Today · 8:00 AM', setting: 'Prenatal appointments'),
  AppNotification(id: 'f2', title: 'Weekly update', description: 'Baby can hear your voice now — try talking to the bump.', when: 'Today · 7:00 AM', setting: 'Pregnancy week updates'),
  AppNotification(id: 'f3', title: 'Baby preparation', description: 'You’re a few items away from finishing the hospital bag.', when: 'Yesterday · 6:00 PM', setting: 'Baby preparation'),
  AppNotification(id: 'f4', title: 'Vaccination reminder', description: 'Ask the pediatrician about baby’s vaccine schedule after birth.', when: '2 days ago', setting: 'Baby checkups & vaccines'),
];

const motherNotificationSettings = ['Prenatal appointments', 'Pregnancy week updates', 'Daily maternal care', 'Healthy habit reminders', 'Baby checkups & vaccines'];
const fatherNotificationSettings = ['Prenatal appointments', 'Pregnancy week updates', 'Daily Dad tasks', 'Baby preparation', 'Baby checkups & vaccines'];