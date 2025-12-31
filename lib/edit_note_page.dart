import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditNotePage extends StatefulWidget {
  final Map note;

  const EditNotePage({super.key, required this.note});

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  final supabase = Supabase.instance.client;

  late TextEditingController titleController;
  late TextEditingController contentController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.note['title']);
    contentController =
        TextEditingController(text: widget.note['content']);
  }

  Future<void> updateNote() async {
    setState(() => isLoading = true);

    try {
      await supabase.from('notes').update({
        'title': titleController.text.trim(),
        'content': contentController.text.trim(),
      }).eq('id', widget.note['id']);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update: $e')),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // 🔷 APP BAR
      appBar: AppBar(
        title: const Text('Edit Catatan'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📝 JUDUL
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Judul',
                prefixIcon: Icon(Icons.title),
              ),
            ),

            const SizedBox(height: 16),

            // 📄 ISI
            TextField(
              controller: contentController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Isi Catatan',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes),
              ),
            ),

            const SizedBox(height: 32),

            // 🔄 BUTTON UPDATE
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.update),
                label: Text(
                  isLoading ? 'Menyimpan...' : 'Update',
                ),
                onPressed: isLoading ? null : updateNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
