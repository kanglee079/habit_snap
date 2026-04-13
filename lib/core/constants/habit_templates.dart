class HabitTemplate {
  final String id;
  final String title;
  final String icon;
  final int colorValue;
  final String category;
  final List<String> goals;
  final bool isPremium;

  const HabitTemplate({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorValue,
    required this.category,
    required this.goals,
    this.isPremium = false,
  });
}

class HabitTemplates {
  static const List<HabitTemplate> all = [
    HabitTemplate(
      id: 'drink_water',
      title: 'Drink Water',
      icon: '💧',
      colorValue: 0xFF06B6D4,
      category: 'Health',
      goals: ['Health'],
    ),
    HabitTemplate(
      id: 'read_10min',
      title: 'Read 10 Minutes',
      icon: '📚',
      colorValue: 0xFF6366F1,
      category: 'Focus',
      goals: ['Focus', 'Productivity'],
    ),
    HabitTemplate(
      id: 'stretch_5min',
      title: 'Stretch 5 Minutes',
      icon: '🧘',
      colorValue: 0xFF10B981,
      category: 'Health',
      goals: ['Health'],
    ),
    HabitTemplate(
      id: 'walk_15min',
      title: 'Walk 15 Minutes',
      icon: '🚶',
      colorValue: 0xFF84CC16,
      category: 'Health',
      goals: ['Health'],
    ),
    HabitTemplate(
      id: 'sleep_before_11',
      title: 'Sleep Before 11 PM',
      icon: '😴',
      colorValue: 0xFF8B5CF6,
      category: 'Health',
      goals: ['Health', 'Focus'],
    ),
    HabitTemplate(
      id: 'study_10min',
      title: 'Study 10 Minutes',
      icon: '📖',
      colorValue: 0xFFF59E0B,
      category: 'Focus',
      goals: ['Focus', 'Productivity'],
    ),
    HabitTemplate(
      id: 'meditate_5min',
      title: 'Meditate 5 Minutes',
      icon: '🧘‍♂️',
      colorValue: 0xFFEC4899,
      category: 'Mindfulness',
      goals: ['Mindfulness'],
    ),
    HabitTemplate(
      id: 'no_social',
      title: 'Reduce Social Media',
      icon: '📵',
      colorValue: 0xFFEF4444,
      category: 'Focus',
      goals: ['Focus', 'Mindfulness'],
    ),
    HabitTemplate(
      id: 'journal',
      title: 'Write Journal',
      icon: '✍️',
      colorValue: 0xFFF97316,
      category: 'Mindfulness',
      goals: ['Mindfulness', 'Productivity'],
    ),
    HabitTemplate(
      id: 'no_snacks',
      title: 'No Snacking',
      icon: '🥗',
      colorValue: 0xFF14B8A6,
      category: 'Health',
      goals: ['Health'],
    ),
    HabitTemplate(
      id: 'exercise',
      title: 'Exercise 30 Minutes',
      icon: '💪',
      colorValue: 0xFF6366F1,
      category: 'Health',
      goals: ['Health'],
      isPremium: true,
    ),
    HabitTemplate(
      id: 'gratitude',
      title: 'Gratitude Practice',
      icon: '🙏',
      colorValue: 0xFFEC4899,
      category: 'Mindfulness',
      goals: ['Mindfulness'],
      isPremium: true,
    ),
    HabitTemplate(
      id: 'deep_work',
      title: 'Deep Work 1 Hour',
      icon: '🎯',
      colorValue: 0xFF8B5CF6,
      category: 'Productivity',
      goals: ['Focus', 'Productivity'],
      isPremium: true,
    ),
    HabitTemplate(
      id: 'no_alcohol',
      title: 'No Alcohol',
      icon: '🍷',
      colorValue: 0xFF10B981,
      category: 'Health',
      goals: ['Health'],
      isPremium: true,
    ),
    HabitTemplate(
      id: 'learn_language',
      title: 'Learn Language',
      icon: '🌍',
      colorValue: 0xFF06B6D4,
      category: 'Productivity',
      goals: ['Productivity', 'Focus'],
      isPremium: true,
    ),
  ];

  static List<HabitTemplate> byGoal(String goal) {
    return all.where((t) => t.goals.contains(goal)).toList();
  }

  static List<HabitTemplate> get free => all.where((t) => !t.isPremium).toList();
  static List<HabitTemplate> get premium => all.where((t) => t.isPremium).toList();
}

class GoalOption {
  final String id;
  final String title;
  final String icon;
  final String description;

  const GoalOption({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
  });
}

class GoalOptions {
  static const List<GoalOption> all = [
    GoalOption(
      id: 'Health',
      title: 'Health',
      icon: '💪',
      description: 'Stay healthy and active',
    ),
    GoalOption(
      id: 'Focus',
      title: 'Focus',
      icon: '🎯',
      description: 'Improve concentration',
    ),
    GoalOption(
      id: 'Productivity',
      title: 'Productivity',
      icon: '⚡',
      description: 'Boost your efficiency',
    ),
    GoalOption(
      id: 'Mindfulness',
      title: 'Mindfulness',
      icon: '🧘',
      description: 'Cultivate inner peace',
    ),
    GoalOption(
      id: 'Custom',
      title: 'Custom',
      icon: '✨',
      description: 'Create your own goals',
    ),
  ];
}
