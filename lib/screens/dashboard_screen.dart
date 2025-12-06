import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/pdf_document.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onLogout;

  const DashboardScreen({super.key, required this.onBack, required this.onLogout});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  List<PDFDocument> _pdfs = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadPDFs();
  }

  Future<void> _loadPDFs() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final pdfs = await _apiService.fetchPDFs(auth.username, auth.password);
      setState(() {
        _pdfs = pdfs;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
        // If 403, maybe logout?
      }
    }
  }

  Future<void> _pickAndUpload() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        setState(() => _isUploading = true);
        File file = File(result.files.single.path!);
        final auth = Provider.of<AuthProvider>(context, listen: false);
        
        await _apiService.uploadPDF(file, auth.username, auth.password);
        
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload Successful")));
        _loadPDFs(); // Refresh list
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Knowledge Base"),
        leading: IconButton(icon: const Icon(LucideIcons.arrowLeft), onPressed: widget.onBack),
        actions: [
          TextButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(LucideIcons.logOut, size: 16, color: Colors.red),
            label: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Upload Area
            GestureDetector(
              onTap: _isUploading ? null : _pickAndUpload,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.3), style: BorderStyle.solid), // Dashed effect requires custom painter, using solid for MVP
                ),
                child: Column(
                   children: [
                     if (_isUploading)
                        const CircularProgressIndicator()
                     else ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.deepPurple.shade50, shape: BoxShape.circle),
                          child: const Icon(LucideIcons.upload, size: 32, color: Colors.deepPurple),
                        ),
                        const SizedBox(height: 16),
                        const Text("Click to Upload PDF", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        const Text("Supported format: .pdf", style: TextStyle(color: Colors.grey)),
                     ]
                   ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // PDF List
            Align(alignment: Alignment.centerLeft, child: Text("Uploaded Documents", style: Theme.of(context).textTheme.titleLarge)),
            const SizedBox(height: 16),
            
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _pdfs.isEmpty 
                    ? const Center(child: Text("No documents uploaded"))
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // Adaptive in real app
                          childAspectRatio: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: _pdfs.length,
                        itemBuilder: (context, index) {
                          final pdf = _pdfs[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.withOpacity(0.1)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                                  child: const Icon(LucideIcons.fileText, color: Colors.red, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(pdf.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text(pdf.uploadedAt.toString().split(' ')[0], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
