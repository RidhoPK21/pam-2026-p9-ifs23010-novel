import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/motivation_provider.dart';
import '../../core/theme/theme_notifier.dart';

class MotivationScreen extends StatefulWidget {
  @override
  State<MotivationScreen> createState() => _MotivationScreenState();
}

class _MotivationScreenState extends State<MotivationScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    final provider = context.read<MotivationProvider>();
    provider.fetchMotivations();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        provider.fetchMotivations();
      }
    });
  }

  String formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return DateFormat("dd MMM yyyy, HH:mm").format(parsed);
    } catch (e) {
      return date;
    }
  }

  void showGenerateDialog() {
    final themeController = TextEditingController();
    final totalController = TextEditingController();

    // Default total diisi 1 karena prompt kita meminta AI menceritakan 1 Pathway panjang
    totalController.text = "1";

    showDialog(
      context: context,
      barrierDismissible: false, // Biar gak bisa close saat loading
      builder: (dialogContext) {
        return Consumer<MotivationProvider>(
          builder: (context, provider, _) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E), // Background gelap dialog
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4), // Tepi tajam LOTM
                side: const BorderSide(color: Color(0xFFD4AF37), width: 1), // Border emas
              ),
              title: const Row(
                children: [
                  Icon(Icons.auto_fix_high, color: Color(0xFF8B0000)), // Icon crimson
                  SizedBox(width: 8),
                  Text(
                    "Meracik Pathway",
                    style: TextStyle(color: Color(0xFFD4AF37)), // Teks Emas
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: themeController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "Tema Kekuatan (Domain)",
                      labelStyle: const TextStyle(color: Colors.white60),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFFD4AF37)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "Jumlah",
                      labelStyle: const TextStyle(color: Colors.white60),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFFD4AF37)),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: provider.isGenerating
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text("Batal", style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000), // Crimson
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: provider.isGenerating
                      ? null
                      : () async {
                    await provider.generate(
                      themeController.text,
                      int.parse(totalController.text),
                    );
                    Navigator.pop(dialogContext);
                  },
                  child: provider.isGenerating
                      ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text("Berdoa ke Deity..."),
                    ],
                  )
                      : const Text("Transcend"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MotivationProvider>();
    // Theme notifier tetap di-watch jika sewaktu-waktu ingin difungsikan,
    // meski sekarang kita mengunci aplikasi di mode Dark LOTM.
    final theme = context.watch<ThemeNotifier>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Latar belakang hitam pekat
      appBar: AppBar(
        title: const Text(
          "Tome of Secrets",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFD4AF37), // Emas Kuno
            letterSpacing: 2,
          ),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 4,
        shadowColor: Colors.black,
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: showGenerateDialog,
        icon: const Icon(Icons.remove_red_eye),
        label: const Text("Ramal Pathway"),
        backgroundColor: const Color(0xFF8B0000), // Crimson
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), // Bentuk kotak klasik
      ),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 120),
              itemCount: provider.motivations.length + 1,
              itemBuilder: (context, index) {
                if (index < provider.motivations.length) {
                  final item = provider.motivations[index];
                  final number = index + 1;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E), // Background kartu gelap
                      borderRadius: BorderRadius.circular(4), // Ujung agak tajam layaknya buku kuno
                      border: Border.all(color: const Color(0xFF3A3A3A), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔥 HEADER KARTU
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Pathway #$number",
                              style: const TextStyle(
                                color: Color(0xFFD4AF37), // Emas
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  formatDate(item.createdAt),
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.menu_book, color: Color(0xFF8B0000), size: 18),
                              ],
                            ),
                          ],
                        ),

                        const Divider(color: Color(0xFF3A3A3A), height: 24, thickness: 1),

                        // 🔥 DESKRIPSI PATHWAY (Hasil Generate)
                        Text(
                          item.text,
                          style: const TextStyle(
                            color: Colors.white70, // Off-white
                            fontSize: 15,
                            height: 1.6, // Spasi baris agar mudah dibaca layaknya novel
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return provider.isLoading
                      ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: Color(0xFFD4AF37)),
                        SizedBox(height: 8),
                        Text("Menembus kabut...", style: TextStyle(color: Colors.white54)),
                      ],
                    ),
                  )
                      : const SizedBox();
                }
              },
            ),
          ),

          // 🔥 OVERLAY LOADING GENERATE
          if (provider.isGenerating)
            Container(
              color: Colors.black.withOpacity(0.6), // Dimming lebih pekat
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF8B0000)), // Crimson loading
                    SizedBox(height: 16),
                    Text(
                      "Menerima wahyu dari Cosmos...",
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}