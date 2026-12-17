
import '../models/sutta_model.dart';
import '../services/database_helper.dart';
import '../screens/sutta_reader_screen.dart';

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
        widget.vagga);
    setState(() {
      suttas = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vagga),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(),
          : suttas.isEmpty
              ? const Center(child: Text('සූත්‍ර හමු නොවීය'),
              : ListView.builder(
                  itemCount: suttas.length,
                  itemBuilder: (context, index) {
                    final sutta = suttas[index];
                    return ListTile(
                      title: Text(sutta.title),
                      subtitle: Text(
                        sutta.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SuttaReaderScreen(sutta: sutta),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}

