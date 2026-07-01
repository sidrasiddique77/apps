class Achievement {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final int targetValue;
  final String unit;
  
  bool isUnlocked;
  double progress;
  num currentValue;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.targetValue,
    required this.unit,
    this.isUnlocked = false,
    this.progress = 0.0,
    this.currentValue = 0,
  });
}
