class GameEvent {
  final String id;
  final String title;
  final String description;
  final int minAge;
  final int maxAge;
  final List<EventOption> options;

  GameEvent({
    required this.id,
    required this.title,
    required this.description,
    this.minAge = 0,
    this.maxAge = 100,
    required this.options,
  });
}

class EventOption {
  final String text;
  final int happinessImpact;
  final int healthImpact;
  final int smartsImpact;
  final int looksImpact;
  final int cashImpact;
  final String outcomeText;
  final String? effectCode; // e.g. "die", "expelled", "fired" for special events

  EventOption({
    required this.text,
    this.happinessImpact = 0,
    this.healthImpact = 0,
    this.smartsImpact = 0,
    this.looksImpact = 0,
    this.cashImpact = 0,
    required this.outcomeText,
    this.effectCode,
  });
}
