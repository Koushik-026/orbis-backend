import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'plot_details_screen.dart'; // Ensure this file exists!

class VentureDetailsScreen extends StatefulWidget {
  final int ventureId;
  final String ventureName;

  const VentureDetailsScreen({
    super.key, 
    required this.ventureId, 
    required this.ventureName
  });

  @override
  State<VentureDetailsScreen> createState() => _VentureDetailsScreenState();
}

class _VentureDetailsScreenState extends State<VentureDetailsScreen> {
  List<dynamic> plots = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPlots();
  }

  Future<void> fetchPlots() async {
    // FIXED URL: We now ask for specific venture plots to avoid 404
    // NOTE: Use '10.0.2.2' for Android Emulator, '127.0.0.1' for Windows
    String baseUrl = 'http://127.0.0.1:8000/api/inventory/ventures';
    String url = '$baseUrl/${widget.ventureId}/plots/'; 
    
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Success! Django sends only the correct plots now.
        setState(() {
          plots = json.decode(response.body);
          isLoading = false;
        });
      } else {
        print("Failed to load plots: ${response.statusCode}");
        print("Response: ${response.body}");
        setState(() { isLoading = false; });
      }
    } catch (e) {
      print("Error: $e");
      setState(() { isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ventureName),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : plots.isEmpty 
          ? const Center(child: Text("No Plots found in this Venture.")) 
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 Columns
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0, // Square cards
              ),
              itemCount: plots.length,
              itemBuilder: (context, index) {
                final plot = plots[index];
                
                // Logic to change border color based on status
                Color statusColor = Colors.green;
                if (plot['status'] == 'Sold') statusColor = Colors.red;
                if (plot['status'] == 'Booked') statusColor = Colors.orange;

                return GestureDetector(
                  onTap: () {
                    // Navigate to Plot Details Screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlotDetailsScreen(plot: plot),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Plot ${plot['plot_number']}", 
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
                          ),
                          const SizedBox(height: 8),
                          Text(
                            plot['status'], 
                            style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)
                          ),
                          const SizedBox(height: 8),
                          Text("${plot['size']} Sq.Yds"),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}