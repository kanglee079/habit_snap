import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int requiredValue;
  final String type; // 'streak' | 'total' | 'days' | 'perfect'

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.requiredValue,
    required this.type,
  });

  static const List<Achievement> all = [
    Achievement(
      id: 'first_habit',
      title: 'First Step',
      description: 'Complete your first habit',
      icon: Icons.star_rounded,
      color: Color(0xFFFFB800),
      requiredValue: 1,
      type: 'total',
    ),
    Achievement(
      id: 'streak_3',
      title: 'On Fire',
      description: 'Maintain a 3-day streak',
      icon: Icons.local_fire_department,
      color: Color(0xFFFF6B35),
      requiredValue: 3,
      type: 'streak',
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Maintain a 7-day streak',
      icon: Icons.emoji_events,
      color: Color(0xFFFFB800),
      requiredValue: 7,
      type: 'streak',
    ),
    Achievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Maintain a 30-day streak',
      icon: Icons.military_tech,
      color: Color(0xFF9B59B6),
      requiredValue: 30,
      type: 'streak',
    ),
    Achievement(
      id: 'total_50',
      title: 'Habit Builder',
      description: 'Complete 50 total habits',
      icon: Icons.check_circle,
      color: Color(0xFF27AE60),
      requiredValue: 50,
      type: 'total',
    ),
    Achievement(
      id: 'total_100',
      title: 'Century Club',
      description: 'Complete 100 total habits',
      icon: Icons.workspace_premium,
      color: Color(0xFFFFB800),
      requiredValue: 100,
      type: 'total',
    ),
    Achievement(
      id: 'perfect_day',
      title: 'Perfect Day',
      description: 'Complete all habits in a day',
      icon: Icons.celebration,
      color: Color(0xFFE74C3C),
      requiredValue: 1,
      type: 'perfect',
    ),
    Achievement(
      id: 'perfect_week',
      title: 'Flawless Week',
      description: 'Complete all habits for 7 consecutive days',
      icon: Icons.auto_awesome,
      color: Color(0xFF3498DB),
      requiredValue: 7,
      type: 'perfect',
    ),
  ];

  static Achievement? getById(String id) {
    return all.cast<Achievement?>().firstWhere(
      (a) => a?.id == id,
      orElse: () => null,
    );
  }
}
