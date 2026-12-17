import 'package:flutter/material.dart';

/// Shape used to draw the "size of" fruit illustration.
enum FruitShape { none, seed, round, oval, long, corn, leafy, pineapple, melon }

/// One week of pregnancy information.
class PregnancyWeek {
  const PregnancyWeek({
    required this.week,
    required this.fruit,
    required this.shape,
    required this.color,
    required this.size,
    required this.stage,
    required this.baby,
    required this.mom,
    required this.tip,
    this.lengthCm,
    this.weightG,
  });

  final int week;
  final String fruit;
  final FruitShape shape;
  final int color;
  final String size;
  final String stage;
  final String baby;
  final String mom;
  final String tip;

  /// Approximate length (crown-to-rump until week 19, head-to-heel from 20).
  final double? lengthCm;

  /// Approximate weight in grams.
  final int? weightG;

  /// e.g. "≈ 25.6 cm · 300 g"
  String get measurements {
    final parts = <String>[];
    if (lengthCm != null) {
      parts.add(lengthCm! < 1 ? '≈ ${(lengthCm! * 10).toStringAsFixed(lengthCm! < 0.1 ? 1 : 0)} mm' : '≈ ${lengthCm!.toStringAsFixed(1)} cm');
    }
    if (weightG != null) {
      parts.add(weightG! >= 1000 ? '${(weightG! / 1000).toStringAsFixed(1).replaceAll('.0', '')} kg' : '$weightG g');
    }
    return parts.join(' · ');
  }
}

enum ArticleKind { momCare, babyCare, support, newborn, learn, info }

/// An educational guide/article.
class GuideArticle {
  const GuideArticle({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.intro,
    required this.tips,
    this.reminder = '',
    this.tipsLabel = 'Practical tips',
    required this.kind,
    this.task = '',
    this.canBookmark = true,
  });

  final String id;
  final String title;
  final String subtitle;
  final String intro;
  final List<String> tips;
  final String reminder;
  final String tipsLabel;
  final ArticleKind kind;

  /// Task text added by "Add to My Tasks" (father support guides).
  final String task;
  final bool canBookmark;
}

/// Child development stage (Infancy, Toddlerhood, Early Childhood).
class DevStage {
  const DevStage({
    required this.name,
    required this.shortName,
    required this.age,
    required this.info,
    required this.milestones,
    required this.activities,
    required this.nutrition,
    required this.tips,
    required this.fatherActivities,
  });

  final String name;
  final String shortName;
  final String age;
  final String info;
  final List<String> milestones;
  final List<String> activities;
  final List<String> nutrition;
  final List<String> tips;
  final List<String> fatherActivities;
}

class Ingredient {
  const Ingredient(this.qty, this.item);
  final String qty;
  final String item;
}

/// A recipe for baby or mom.
class Recipe {
  const Recipe({
    required this.id,
    required this.forBaby,
    required this.color,
    required this.title,
    required this.age,
    required this.time,
    required this.serves,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.stage = '',
  });

  final String id;
  final bool forBaby;

  /// 'infant', 'toddler', 'child' or 'mom' ('' = infant for baby recipes).
  final String stage;

  /// 0 infancy, 1 toddler, 2 early childhood, -1 for Mom.
  int get group => !forBaby ? -1 : (stage == 'toddler' ? 1 : (stage == 'child' ? 2 : 0));
  final Color color;
  final String title;
  final String age;
  final String time;
  final String serves;
  final String description;
  final List<Ingredient> ingredients;
  final List<String> steps;
}

/// A food group in the nutrition guide.
class FoodGroup {
  const FoodGroup(this.name, this.color, this.items);
  final String name;
  final Color color;
  final List<String> items;
}

/// An upcoming reminder on the dashboards.
class Reminder {
  const Reminder({
    this.id = '',
    required this.title,
    required this.date,
    required this.detail,
    this.category = '',
  });
  final String id;
  final String title;

  /// Date and time of the reminder.
  final DateTime date;

  /// Short note shown under the title (e.g. "9:00 AM · Bring records").
  final String detail;

  /// Notification Settings switch this reminder belongs to.
  final String category;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'detail': detail,
        'category': category,
      };

  static Reminder? fromMap(Map<String, dynamic> m) {
    final d = DateTime.tryParse((m['date'] ?? '').toString());
    if (d == null) return null;
    return Reminder(
      id: (m['id'] ?? '').toString(),
      title: (m['title'] ?? '').toString(),
      date: d,
      detail: (m['detail'] ?? '').toString(),
      category: (m['category'] ?? '').toString(),
    );
  }
}

/// One weight/height measurement of the child.
class GrowthEntry {
  const GrowthEntry({required this.id, required this.date, required this.weightKg, required this.heightCm});

  final String id;
  final DateTime date;
  final double weightKg;
  final double heightCm;

  /// Body mass index = kg / m².
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  Map<String, dynamic> toMap() =>
      {'id': id, 'date': date.toIso8601String(), 'w': weightKg, 'h': heightCm};

  static GrowthEntry? fromMap(Map<String, dynamic> m) {
    final d = DateTime.tryParse((m['date'] ?? '').toString());
    final w = (m['w'] as num?)?.toDouble();
    final h = (m['h'] as num?)?.toDouble();
    if (d == null || w == null || h == null || h <= 0) return null;
    return GrowthEntry(id: (m['id'] ?? '').toString(), date: d, weightKg: w, heightCm: h);
  }
}

/// A notification in the notifications screen.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.when,
    this.setting = '',
  });
  final String id;
  final String title;
  final String description;
  final String when;

  /// Name of the Notification Settings switch that controls this reminder.
  final String setting;
}

/// A group of baby preparation checklist items.
class PrepCategory {
  const PrepCategory(this.title, this.items);
  final String title;
  final List<String> items;
}

/// How a guide section is styled.
enum GuideTone { info, doThis, avoid, warning, product }

/// One section of a richer guide (e.g. "Foods to avoid").
class GuideSection {
  const GuideSection(this.title, this.items, {this.tone = GuideTone.info, this.note = ''});

  final String title;
  final List<String> items;
  final GuideTone tone;
  final String note;
}

/// A guide page made of several sections, with its sources.
class GuideTopic {
  const GuideTopic({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.intro,
    required this.sections,
    this.sources = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String intro;
  final List<GuideSection> sections;
  final List<String> sources;
}

/// A health condition the Mother can select in Healthy Lifestyle.
class HealthCondition {
  const HealthCondition(this.id, this.label, this.advice);

  final String id;
  final String label;

  /// Lifestyle advice that is safe/allowed with this condition.
  final List<String> advice;
}