import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: const EmptyState(
        icon: Icons.download,
        title: 'No downloads yet',
        message:
            'Import videos to see them here. Downloads will show file size, quality and progress.',
      ),
    );
  }
}
