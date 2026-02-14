import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'venture_details_screen.dart'; 
import 'my_bookings_screen.dart'; // <--- Ensure this import is here!

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<dynamic> ventures = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchVentures();
  }

  Future<void> fetchVentures() async {
    // NOTE: Use '10.0.2.2' for Android Emulator, '127.0.0.1' for Windows/Web
    String url = 'http://127.0.0.1:8000/api/inventory/ventures/';
    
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
        setState(() {
          ventures = json.decode(response.body);
          isLoading = false;
        });
      } else {
        print("Failed to load ventures. Code: ${response.statusCode}");
        setState(() { isLoading = false; });
      }
    } catch (e) {
      print("Error fetching data: $e");
      setState(() { isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orbis Dashboard"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // --- NEW BUTTON: My Bookings ---
          IconButton(
            icon: const Icon(Icons.assignment), // The Clipboard Icon
            tooltip: 'My Bookings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
              );
            },
          ),

          // --- EXISTING BUTTON: Logout ---
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear(); 
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/'); 
              }
            },
          )
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ventures.isEmpty 
          ? const Center(child: Text("No Ventures Found (or Access Denied)")) 
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ventures.length,
              itemBuilder: (context, index) {
                final venture = ventures[index];
                
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VentureDetailsScreen(
                          ventureId: venture['id'],         
                          ventureName: venture['name'],     
                        ),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Placeholder Image 
                        Container(
                          height: 150,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          ),
                          child: const Icon(Icons.landscape, size: 60, color: Colors.white54),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                venture['name'], 
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(venture['location'], style: const TextStyle(color: Colors.grey)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "${venture['available_plots']} Plots Available",
                                style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}