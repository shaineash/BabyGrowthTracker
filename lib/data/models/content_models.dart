import 'package:flutter/material.dart';

/// One week (or range) of pregnancy information.
class PregnancyWeek {
  const PregnancyWeek({
    required this.week,
    required this.size,
    required this.stage,
    required this.baby,
    required this.mom,
    required this.tip,
  });

  final int week;
  final String size;
  final String stage;
  final String baby;
  final String mom;
  final String tip;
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
  });

  final String id;
  final bool forBaby;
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
  const Reminder({required this.title, required this.date, required this.detail});
  final String title;
  final DateTime date;
  final String detail;
}

/// A notification in the notifications screen.
class AppNotification {
  const AppNotification({required this.id, required this.title, required this.description, required this.when});
  final String id;
  final String title;
  final String description;
  final String when;
}

/// A group of baby preparation checklist items.
class PrepCategory {
  const PrepCategory(this.title, this.items);
  final String title;
  final List<String> items;
}
