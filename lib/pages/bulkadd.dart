import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';

class bulkadd extends StatefulWidget {
  const bulkadd({Key? key}) : super(key: key);

  @override
  State<bulkadd> createState() => _bulkaddState();
}

class _bulkaddState extends State<bulkadd> {
  final TextEditingController _jsonController = TextEditingController();
  bool _isSubmitting = false;
  String _statusMessage = '';

  Future<void> _submitData() async {
    setState(() {
      _isSubmitting = true;
      _statusMessage = '';
    });

    try {
      String input = _jsonController.text.trim();
      if (input.isEmpty) throw Exception("Input is empty.");

      dynamic decoded = json.decode(input);
      List<dynamic> products;

      if (decoded is Map<String, dynamic>) {
        products = [decoded];
      } else if (decoded is List) {
        products = decoded;
      } else {
        throw Exception("Input must be a JSON object or an array of objects.");
      }

      int successCount = 0;
      for (var product in products) {
        if (product is Map<String, dynamic>) {
          product["imageurl"] = product["imageurl"] ?? "";
          await FirebaseFirestore.instance.collection('products').add(product);
          successCount++;
        } else {
          throw Exception("Each item must be a JSON object.");
        }
      }

      setState(() {
        _statusMessage = "✅ Successfully added $successCount products.";
      });
    } catch (e) {
      setState(() {
        _statusMessage = "❌ Error: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bulk Add Products"),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
        child: ListView(
          children: [
            Text(
              "Bulk Product Uploader",
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade400),
            const SizedBox(height: 6),
            Text(
              "📌 Instructions",
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text(
              "- Adds products only to the 'All Products' list.\n"
                  "- Use the 'Add Items' page for New Arrivals / Best Sellers.\n"
                  "- JSON should be a single object or an array of objects.\n"
                  "- Leave the 'imageurl' field empty.",
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            Text(
              "📝 Paste JSON product data below",
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _jsonController,
                maxLines: 20,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(12),
                  border: InputBorder.none,
                  hintText: '{ "name": "Product", "price": 100 }',
                ),
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitData,
                icon: _isSubmitting
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
                    : const Icon(Icons.upload),
                label: Text(
                  _isSubmitting ? "Submitting..." : "Submit to Firestore",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_statusMessage.isNotEmpty)
              Text(
                _statusMessage,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _statusMessage.startsWith("✅") ? Colors.green : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
