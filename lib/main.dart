import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'models/ticket.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TicketAdapter());
  await Hive.openBox<Ticket>('tickets');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ticket Vault',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.dark,
      home: TicketListScreen(),
    );
  }
}

class TicketListScreen extends StatelessWidget {
  final Box<Ticket> ticketBox = Hive.box<Ticket>('tickets');

  TicketListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ticket Vault")),
      body: ValueListenableBuilder(
        valueListenable: ticketBox.listenable(),
        builder: (context, Box<Ticket> box, _) {
          // Remove ingressos com data passada antes de exibir
          _deletePastTickets(box);

          // Converte para lista e ordena por data
          List<Ticket> tickets = box.values.toList();
          tickets.sort((a, b) => a.date.compareTo(b.date));

          if (tickets.isEmpty) return const Center(child: Text("Nenhum ingresso"));

          return ListView.builder(
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return ListTile(
                title: Text(ticket.name),
                subtitle: ticket.ticketType.isEmpty
                    ? Text(DateFormat('dd/MM/yyyy').format(ticket.date))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(DateFormat('dd/MM/yyyy').format(ticket.date)),
                          Text(ticket.ticketType, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                        ],
                      ),
                isThreeLine: ticket.ticketType.isNotEmpty,
                onTap: () => _showImage(context, ticket.imagePath),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editTicket(context, ticket),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => ticket.delete(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNewTicket(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showImage(BuildContext context, String path) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    )));
  }

  Future<void> _editTicket(BuildContext context, Ticket ticket) async {
    final nameController = TextEditingController(text: ticket.name);
    DateTime? selectedDate = ticket.date;
    String? imagePath = ticket.imagePath;
    String ticketType = ticket.ticketType;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Editar Ingresso"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nome do Show"),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => selectedDate = date);
                },
                child: Text(selectedDate == null
                    ? "Selecionar Data"
                    : DateFormat('dd/MM/yyyy').format(selectedDate!)),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: ticketType.isEmpty ? null : ticketType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Entrada (opcional)',
                ),
                hint: const Text('Selecione ou deixe em branco'),
                items: const [
                  DropdownMenuItem(value: 'Solidário', child: Text('Solidário')),
                  DropdownMenuItem(value: 'Meia Entrada', child: Text('Meia Entrada')),
                ],
                onChanged: (value) => setState(() => ticketType = value ?? ''),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                  if (image != null) setState(() => imagePath = image.path);
                },
                child: Text(imagePath == null ? "Escolher Foto" : "Foto Selecionada"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && selectedDate != null && imagePath != null) {
                  final updatedTicket = Ticket(
                    name: nameController.text,
                    date: selectedDate!,
                    imagePath: imagePath!,
                    ticketType: ticketType,
                  );
                  ticketBox.put(ticket.key, updatedTicket);
                  Navigator.pop(context);
                }
              },
              child: const Text("Salvar"),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePastTickets(Box<Ticket> box) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final ticket in box.values.toList()) {
      final ticketDate = DateTime(ticket.date.year, ticket.date.month, ticket.date.day);
      if (ticketDate.isBefore(today)) {
        ticket.delete();
      }
    }
  }

  Future<void> _addNewTicket(BuildContext context) async {
    final nameController = TextEditingController();
    DateTime? selectedDate;
    String? imagePath;
    String ticketType = '';

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Novo Ingresso"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nome do Show"),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => selectedDate = date);
                },
                child: Text(selectedDate == null 
                    ? "Selecionar Data" 
                    : DateFormat('dd/MM/yyyy').format(selectedDate!)),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: ticketType.isEmpty ? null : ticketType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Entrada (opcional)',
                ),
                hint: const Text('Selecione ou deixe em branco'),
                items: const [
                  DropdownMenuItem(value: 'Solidário', child: Text('Solidário')),
                  DropdownMenuItem(value: 'Meia Entrada', child: Text('Meia Entrada')),
                ],
                onChanged: (value) => setState(() => ticketType = value ?? ''),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                  if (image != null) setState(() => imagePath = image.path);
                },
                child: Text(imagePath == null ? "Escolher Foto" : "Foto Selecionada"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && selectedDate != null && imagePath != null) {
                  final newTicket = Ticket(
                    name: nameController.text,
                    date: selectedDate!,
                    imagePath: imagePath!,
                    ticketType: ticketType,
                  );
                  Hive.box<Ticket>('tickets').add(newTicket);
                  Navigator.pop(context);
                }
              },
              child: const Text("Salvar"),
            ),
          ],
        ),
      ),
    );
  }
}