class Relationship {
  String name;
  String type; // "Parent", "Sibling", "Friend", "Lover", "Ex"
  int relationshipLevel; // 0 to 100
  bool isDeceased;
  int age;
  String gender;
  bool isOnBirthControl;

  Relationship({
    required this.name,
    required this.type,
    this.relationshipLevel = 50,
    this.isDeceased = false,
    required this.age,
    required this.gender,
    this.isOnBirthControl = false,
  });

  Relationship clone() {
    return Relationship(
      name: name,
      type: type,
      relationshipLevel: relationshipLevel,
      isDeceased: isDeceased,
      age: age,
      gender: gender,
      isOnBirthControl: isOnBirthControl,
    );
  }
}
