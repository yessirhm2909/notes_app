import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddNotePage extends StatefulWidget {
  const AddNotePage({super.key});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // 🔢 LANGSUNG MULAI DARI NOMOR 1
    contentController.text = '1. ';
    contentController.selection = TextSelection.collapsed(
      offset: contentController.text.length,
    );
  }

  Future<void> saveNote() async {
    if (titleController.text.isEmpty || contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul & isi wajib diisi')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await supabase.from('notes').insert({
        'title': titleController.text.trim(),
        'content': contentController.text.trim(),
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Tambah Catatan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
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

            // 📄 ISI CATATAN (AUTO 1. 2. 3.)
            TextField(
              controller: contentController,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              inputFormatters: [
                NumberedListFormatter(),
              ],
              decoration: const InputDecoration(
                labelText: 'Isi Catatan',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.format_list_numbered),
              ),
            ),

            const SizedBox(height: 32),

            // 💾 SIMPAN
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
                    : const Icon(Icons.save),
                label: Text(isLoading ? 'Menyimpan...' : 'Simpan'),
                onPressed: isLoading ? null : saveNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔢 AUTO NUMBER LIST FORMATTER (ENTER = NEXT NUMBER)
class NumberedListFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.endsWith('\n')) {
      final lines = newValue.text.split('\n');
      final nextNumber = lines.length;
      final newText = '${newValue.text}$nextNumber. ';
      return TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
    return newValue;
  }
}
