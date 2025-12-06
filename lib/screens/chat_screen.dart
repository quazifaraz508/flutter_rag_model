import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/reference_sidebar.dart';

class ChatScreen extends StatefulWidget {
  final VoidCallback onNavigateToAdmin;

  const ChatScreen({super.key, required this.onNavigateToAdmin});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100, // extra buffer
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Auto-scroll when messages change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Logic to scroll only if already near bottom or new user message could be added here
      // For now, simple scroll to bottom on every update
      if (chatProvider.isLoading) {
         _scrollToBottom();
      }
    });

    return Scaffold(
      // Drawer for references (Sidebar)
      endDrawer: const ReferenceSidebar(),
      // We manually control the drawer via provider state if we want, 
      // but Scaffold drawer is usually triggered by gesture or API. 
      // Let's use a Stack or Row for the "Overlay" effect if we want strictly like React.
      // But EndDrawer is cleaner in Flutter.  
      // We will open it programmatically when reference is selected.
      
      body: Stack(
        children: [
          Column(
            children: [
              // HEADER
              Container(
                padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, bottom: 10, left: 16, right: 16),
                color: Theme.of(context).cardColor,
                child: Row(
                  children: [
                    Image.asset('assets/logo.png', height: 32, errorBuilder: (_,__,___) => const SizedBox()), // Placeholder
                    if (providerHasLogo()) const SizedBox(width: 10),
                    const SizedBox(width: 8),
                    Container(width: 2, height: 20, color: Colors.grey.withOpacity(0.3)),
                    const SizedBox(width: 10),
                    const Text("RAG Knowledge Base", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepPurple)),
                    
                    const Spacer(),
                    
                    IconButton(
                      icon: Icon(themeProvider.isDarkMode ? LucideIcons.sun : LucideIcons.moon),
                      onPressed: () => themeProvider.toggleTheme(!themeProvider.isDarkMode),
                    ),
                    
                    TextButton.icon(
                      onPressed: widget.onNavigateToAdmin,
                      icon: const Icon(LucideIcons.lock, size: 16),
                      label: const Text("Admin"),
                      style: TextButton.styleFrom(foregroundColor: Colors.grey),
                    ),
                  ],
                ),
              ),

              // CHAT AREA
              Expanded(
                child: chatProvider.messages.isEmpty
                    ? Center(child: Text("What do you want to know today?", style: TextStyle(color: Colors.grey[400], fontSize: 18)))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: chatProvider.messages.length,
                        itemBuilder: (context, index) {
                          return MessageBubble(message: chatProvider.messages[index]);
                        },
                      ),
              ),

              // INPUT AREA
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withOpacity(0.9),
                  border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            hintText: "Ask a question...",
                            filled: true,
                            fillColor: Theme.of(context).scaffoldBackgroundColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          ),
                          onSubmitted: (val) {
                             chatProvider.sendMessage(val);
                             _controller.clear();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      FloatingActionButton(
                        onPressed: chatProvider.isLoading
                          ? null // Stop?
                          : () {
                              chatProvider.sendMessage(_controller.text);
                              _controller.clear();
                            },
                        backgroundColor: Colors.deepPurple,
                        child: chatProvider.isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(LucideIcons.send, color: Colors.white),
                        mini: true,
                        elevation: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // Reference Sidebar Overlay
          if (chatProvider.showReference)
            const Positioned(
              top: 0, right: 0, bottom: 0,
              width: 400, // Fixed width for sidebar
              child: ReferenceSidebar(),
            ),
        ],
      ),
    );
  }

  bool providerHasLogo() {
     return false; // stub
  }
}
