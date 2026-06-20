import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/models/memory_model.dart';
import '../../data/services/memory_service.dart';
import '../widgets/add_memory_dialog.dart';
import '../widgets/memory_tile.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  final memoryService = MemoryService();
  List<MemoryModel> memories = [];
  bool isLoading = true;

  Future<void> loadMemories() async {
    try {
      if (kDebugMode) debugPrint('Loading memories...');
      final result = await memoryService.getMemories();
      if (kDebugMode) debugPrint('Memories loaded: ${result.length}');
      setState(() {
        memories = result;
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Memory error: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load memories.')),
      );
    }
  }

  Future<void> addMemory() async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => const AddMemoryDialog(),
    );

    if (value == null || value.isEmpty) return;
    await memoryService.addMemory(value);
    await loadMemories();
  }

  Future<void> deleteMemory(String id) async {
    await memoryService.deleteMemory(id);
    await loadMemories();
  }

  @override
  void initState() {
    super.initState();
    loadMemories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.25),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FloatingActionButton(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          onPressed: addMemory,
          child: const Icon(Icons.add_rounded),
        ),
      ),
      body: MailMindBackground(
        child: SafeArea(
          bottom: false,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: loadMemories,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          Expanded(
                            child: Text(
                              'Memories',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: addMemory,
                            icon: const Icon(Icons.add_circle_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (memories.isEmpty)
                        SizedBox(
                          height: 420,
                          child: Center(
                            child: MailMindCard(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.psychology_rounded,
                                    size: 54,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No memories yet',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Add preferences so MailMind can personalize responses for you.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...memories.map(
                          (memory) => MemoryTile(
                            memory: memory,
                            onDelete: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('Delete Memory'),
                                    content: const Text('Delete this memory?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  );
                                },
                              );
                              if (confirm == true) await deleteMemory(memory.id);
                            },
                          ),
                        ),
                      const SizedBox(height: 14),
                      MailMindCard(
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: AppTheme.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Memories help MailMind personalize its responses for you.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
