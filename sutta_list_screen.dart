import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../models/sutta_model.dart';
import '../services/database_helper.dart';
import 'sutta_reader_screen.dart';

class SuttaListScreen extends StatefulWidget {
  final String nikaya;
  final String book;
  final String vagga;

  const SuttaListScreen({
    super.key,
    required this.nikaya,
    required this.book,
    required this.vagga,
  });

  @override
  State<SuttaListScreen> createState() => _SuttaListScreenState();
}

class _SuttaListScreenState extends State<SuttaListScreen> {
  List<Sutta> suttas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSuttas();
  }

  Future<void> _loadSuttas() async {
    final data = await DatabaseHelper.instance.getSuttasByFilter(
      widget.nikaya,
      widget.book,
      widget.vagga,
    );
    setState(() {
      suttas = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupedSuttas = groupBy(suttas, (Sutta s) => s.vagga);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.vagga, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : suttas.isEmpty
              ? const Center(
                  child: Text('සුත්‍ර හමුවුනේ නැත',
                      style: TextStyle(color: Colors.white)),
                )
              : ListView(
                  children: groupedSuttas.entries.map((entry) {
                    final vaggaName = entry.key;
                    final vaggaSuttas = entry.value;

                    return ExpansionTile(
                      title: Text(
                        vaggaName,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      iconColor: Colors.white,
                      collapsedIconColor: Colors.white70,
                      children: vaggaSuttas.map((sutta) {
                        return ListTile(
                          title: Text(sutta.title,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text(sutta.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SuttaReaderScreen(sutta: sutta),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    );
                  }).toList(),
                ),
    );
  }
}
