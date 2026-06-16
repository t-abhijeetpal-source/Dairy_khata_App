import 'package:flutter/material.dart';

import '../models/voice_command_result.dart';

class CustomerDisambiguationSheet extends StatelessWidget {
  const CustomerDisambiguationSheet({
    super.key,
    required this.candidates,
    required this.onSelected,
    this.title = 'कृपया ग्राहक चुनें',
  });

  final List<VoiceCustomerCandidate> candidates;
  final ValueChanged<VoiceCustomerCandidate> onSelected;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...candidates.map(
              (c) => ListTile(
                title: Text(c.name),
                subtitle: Text(c.shift == 'evening' ? 'शाम' : 'सुबह'),
                onTap: () => onSelected(c),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
