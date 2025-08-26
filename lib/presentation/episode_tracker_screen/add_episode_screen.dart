import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/anime_episode.dart';
import '../../services/anime_episode_service.dart';

class AddEpisodeScreen extends StatefulWidget {
  const AddEpisodeScreen({Key? key}) : super(key: key);

  @override
  State<AddEpisodeScreen> createState() => _AddEpisodeScreenState();
}

class _AddEpisodeScreenState extends State<AddEpisodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _episodeController = TextEditingController();
  DateTime? _airDate;
  bool _isLoading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _airDate == null) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Not logged in');
      final episode = AnimeEpisode(
        id: '', // id will be omitted in toMap, so Supabase generates it
        animeTitle: _titleController.text.trim(),
        episodeNumber: int.parse(_episodeController.text.trim()),
        airDate: _airDate!,
        isWatched: false,
        userId: user.id,
        reminderSet: false,
      );
  await Supabase.instance.client.from('anime_episodes').insert(episode.toMap());
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Episode')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Anime Title'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _episodeController,
                decoration: const InputDecoration(labelText: 'Episode Number'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || int.tryParse(v) == null ? 'Enter a valid number' : null,
              ),
              ListTile(
                title: Text(_airDate == null ? 'Pick Air Date' : 'Air Date: ${_airDate!.toLocal()}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _airDate = picked);
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const Spacer(),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Add Episode'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
