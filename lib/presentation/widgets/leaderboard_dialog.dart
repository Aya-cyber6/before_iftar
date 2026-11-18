import 'package:flutter/material.dart';
import '../../data/local/database_helper.dart';

class LeaderboardDialog extends StatelessWidget {// A dialog widget that displays the leaderboard of the fastest chefs based on their performance in the game. It fetches data from a local SQLite database and presents it in a user-friendly format.
  const LeaderboardDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: const Color(0xFFFFF9E6), // Parchment theme
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 30),
                SizedBox(width: 8),
                Text(
                  'EN HIZLI ŞEFLER',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4E342E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'SQLite Tabanlı Rekor Tablosu',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const Divider(height: 24, thickness: 1.5, color: Color(0xFFD7CCC8)),

            // SQLite Data Stream/Future
            FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseHelper.instance.getLeaderboard(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(color: Colors.deepOrange),
                  );
                }

                final records = snapshot.data ?? [];
                if (records.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Text(
                      'Henüz tamamlanmış bir yemek yok!\nİftara yetiş ve ilk rekoru kır.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.brown, fontSize: 14),
                    ),
                  );
                }

                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const Divider(height: 10, color: Color(0xFFEFEBE9)),
                    itemBuilder: (ctx, index) {
                      final item = records[index];
                      final secondsLeft = item['secondsLeft'] as int;
                      final min = secondsLeft ~/ 60;
                      final sec = secondsLeft % 60;
                      final timeFormatted = '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';

                      Color badgeColor = Colors.grey.shade400;
                      if (index == 0) badgeColor = Colors.amber.shade700;
                      if (index == 1) badgeColor = Colors.blueGrey.shade400;
                      if (index == 2) badgeColor = Colors.brown.shade400;

                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: badgeColor,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                        title: Text(
                          item['recipeName'] ?? 'Tarif',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF3E2723)),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.deepOrange.shade200),
                          ),
                          child: Text(
                            '+$timeFormatted kaldı',
                            style: TextStyle(
                              color: Colors.deepOrange.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('KAPAT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}