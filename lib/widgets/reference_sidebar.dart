import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class ReferenceSidebar extends StatelessWidget {
  const ReferenceSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final ref = chatProvider.selectedReference;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 400, // Fixed width matching the ChatScreen call
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Source Reference", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                IconButton(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => chatProvider.closeReference(),
                ),
              ],
            ),
          ),

          if (ref == null)
            const Expanded(child: Center(child: Text("No reference selected")))
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                   // Metadata Card
                   Container(
                     padding: const EdgeInsets.all(12),
                     decoration: BoxDecoration(
                       color: isDark ? Colors.grey[800] : Colors.deepPurple[50],
                       borderRadius: BorderRadius.circular(8),
                       border: Border.all(color: isDark ? Colors.grey[700]! : Colors.deepPurple[100]!),
                     ),
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text("Source Document:", style: TextStyle(color: isDark ? Colors.deepPurple[200] : Colors.deepPurple[800], fontSize: 12, fontWeight: FontWeight.bold)),
                         const SizedBox(height: 4),
                         Row(
                           children: [
                             const Icon(LucideIcons.fileText, size: 16, color: Colors.deepPurple),
                             const SizedBox(width: 8),
                             Expanded(child: Text(ref.pdfName, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.deepPurple))),
                           ],
                         ),
                         const SizedBox(height: 8),
                         Container(
                           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                           decoration: BoxDecoration(
                             color: Theme.of(context).cardColor,
                             borderRadius: BorderRadius.circular(4),
                             border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
                           ),
                           child: Text("Page ${ref.pageNumber}", style: const TextStyle(fontSize: 12, color: Colors.deepPurple)),
                         ),
                       ],
                     ),
                   ),
                   const SizedBox(height: 16),

                   // Image if available
                   if (ref.imageUrl != null && ref.imageUrl!.isNotEmpty)
                     Column(
                       children: [
                         GestureDetector(
                           onTap: () {
                             // Opens a simple full screen dialog for the image
                             showDialog(
                               context: context,
                               builder: (_) => Dialog(
                                 insetPadding: EdgeInsets.zero,
                                 backgroundColor: Colors.transparent,
                                 child: InteractiveViewer(
                                   child: Image.network(ref.imageUrl!),
                                 ),
                               ),
                             );
                           },
                           child: ClipRRect(
                             borderRadius: BorderRadius.circular(8),
                             child: Image.network(
                               ref.imageUrl!,
                               fit: BoxFit.cover,
                               loadingBuilder: (ctx, child, progress) {
                                 if (progress == null) return child;
                                 return const Center(child: CircularProgressIndicator());
                               },
                               errorBuilder: (ctx, _, __) => const Text("Failed to load image"),
                             ),
                           ),
                         ),
                         const SizedBox(height: 8),
                         const Row(
                           mainAxisAlignment: MainAxisAlignment.end,
                           children: [Icon(LucideIcons.zoomIn, size: 14, color: Colors.grey), SizedBox(width: 4), Text("Tap to zoom", style: TextStyle(fontSize: 12, color: Colors.grey))],
                         ),
                         const SizedBox(height: 16),
                       ],
                     ),

                   // Text Content (Markdown)
                   MarkdownBody(data: ref.text),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
