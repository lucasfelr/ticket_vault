import 'package:hive/hive.dart';

part 'ticket.g.dart'; // Isso será gerado automaticamente

@HiveType(typeId: 0)
class Ticket extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String imagePath;

  @HiveField(3)
  final String ticketType;

  Ticket({
    required this.name,
    required this.date,
    required this.imagePath,
    required this.ticketType,
  });
}