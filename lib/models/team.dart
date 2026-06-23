class TeamSlot {
  final int pokemonId;
  final String pokemonName;
  final String spriteUrl;
  String? chosenAbility;
  String? chosenItem;
  List<String> chosenMoves;

  TeamSlot({
    required this.pokemonId,
    required this.pokemonName,
    required this.spriteUrl,
    this.chosenAbility,
    this.chosenItem,
    List<String>? chosenMoves,
  }) : chosenMoves = chosenMoves ?? [];

  Map<String, dynamic> toJson() => {
        'pokemonId': pokemonId,
        'pokemonName': pokemonName,
        'spriteUrl': spriteUrl,
        'chosenAbility': chosenAbility,
        'chosenItem': chosenItem,
        'chosenMoves': chosenMoves,
      };

  factory TeamSlot.fromJson(Map<String, dynamic> json) => TeamSlot(
        pokemonId: json['pokemonId'],
        pokemonName: json['pokemonName'],
        spriteUrl: json['spriteUrl'],
        chosenAbility: json['chosenAbility'],
        chosenItem: json['chosenItem'],
        chosenMoves: List<String>.from(json['chosenMoves'] ?? []),
      );
}

class Team {
  int? id;
  String name;
  List<TeamSlot> slots;

  Team({this.id, required this.name, List<TeamSlot>? slots})
      : slots = slots ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slots': slots.map((s) => s.toJson()).toList(),
      };

  factory Team.fromJson(Map<String, dynamic> json) => Team(
        id: json['id'],
        name: json['name'],
        slots: (json['slots'] as List)
            .map((s) => TeamSlot.fromJson(s))
            .toList(),
      );
}