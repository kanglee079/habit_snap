import 'dart:math';

class MotivationQuote {
  final String text;
  final String? author;

  const MotivationQuote({required this.text, this.author});
}

class DailyMotivation {
  static final List<MotivationQuote> quotes = [
    const MotivationQuote(
      text: 'Small daily improvements are the key to staggering long-term results.',
      author: 'Unknown',
    ),
    const MotivationQuote(
      text: "It's not about being perfect. It's about being better than you were yesterday.",
    ),
    const MotivationQuote(
      text: 'Success is the sum of small efforts repeated day in and day out.',
      author: 'Robert Collier',
    ),
    const MotivationQuote(
      text: 'The secret of getting ahead is getting started.',
      author: 'Mark Twain',
    ),
    const MotivationQuote(
      text: "You don't have to be great to start, but you have to start to be great.",
      author: 'Zig Ziglar',
    ),
    const MotivationQuote(
      text: 'Motivation gets you started. Habit keeps you going.',
    ),
    const MotivationQuote(
      text: 'Habits are the compound interest of self-improvement.',
      author: 'James Clear',
    ),
    const MotivationQuote(
      text: 'We are what we repeatedly do. Excellence, then, is not an act, but a habit.',
      author: 'Aristotle',
    ),
    const MotivationQuote(
      text: 'The only way to do great work is to love what you do.',
      author: 'Steve Jobs',
    ),
    const MotivationQuote(
      text: 'Your habits will determine your future.',
      author: 'Jack Canfield',
    ),
    const MotivationQuote(
      text: 'First forget inspiration. Habit is more dependable.',
      author: 'Octavia Butler',
    ),
    const MotivationQuote(
      text: "Every action you take is a vote for the type of person you wish to become.",
      author: 'James Clear',
    ),
    const MotivationQuote(
      text: 'Discipline is choosing between what you want now and what you want most.',
      author: 'Abraham Lincoln',
    ),
    const MotivationQuote(
      text: 'Start where you are. Use what you have. Do what you can.',
      author: 'Arthur Ashe',
    ),
    const MotivationQuote(
      text: 'A journey of a thousand miles begins with a single step.',
      author: 'Lao Tzu',
    ),
  ];

  static MotivationQuote getForDay(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final random = Random(seed);
    return quotes[random.nextInt(quotes.length)];
  }
}
