import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PlotDetailsScreen extends StatefulWidget {
  final dynamic plot; 

  const PlotDetailsScreen({super.key, required this.plot});

  @override
  State<PlotDetailsScreen> createState() => _PlotDetailsScreenState();
}

class _PlotDetailsScreenState extends State<PlotDetailsScreen> {
  bool isBooking = false;

  Future<void> bookPlot() async {
    setState(() { isBooking = true; });

    // NOTE: Use '10.0.2.2' for Emulator, '127.0.0.1' for Windows
    String url = 'http://127.0.0.1:8000/api/finance/bookings/create/';

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // 1. Prepare the data to send
      Map<String, String> bookingData = {
        'venture': widget.plot['venture'].toString(), // <--- THE FIX: Sending Venture ID
        'plot': widget.plot['id'].toString(),         // Sending Plot ID
        'status': 'PENDING',
        'total_amount': widget.plot['base_price'].toString(), 
      };

      print("Sending Booking Data: $bookingData"); // Debug print

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $token', 
        },
        body: bookingData,
      );

      if (response.statusCode == 201) {
        // Success! (201 means Created)
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Booking Request Sent! Admin will contact you.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 4),
            ),
            );
            Navigator.pop(context); // Go back to the previous screen
        }
      } else {
        // Failure
        print("Booking Failed. Code: ${response.statusCode}");
        print("Server Response: ${response.body}");
        
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Booking Failed: ${response.body}'),
              backgroundColor: Colors.red,
            ),
            );
        }
      }
    } catch (e) {
      print("Error: $e");
      if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Connection Error')),
          );
      }
    }
    
    if (mounted) setState(() { isBooking = false; });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Check Status (Fixing the Uppercase Issue)
    // We check for both "AVAILABLE" and "Available" just to be safe
    String status = widget.plot['status'].toString().toUpperCase(); 
    bool isAvailable = status == 'AVAILABLE';

    return Scaffold(
      appBar: AppBar(
        title: Text("Plot ${widget.plot['plot_number']}"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big Placeholder Image
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.teal[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.landscape, size: 100, color: Colors.teal),
            ),
            const SizedBox(height: 24),
            
            // Price and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Display Price
                Text(
                  "₹${widget.plot['base_price']}", 
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                // Display Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAvailable ? Colors.green[100] : Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.plot['status'],
                    style: TextStyle(
                      color: isAvailable ? Colors.green[800] : Colors.red[800],
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Details List
            Text("Size: ${widget.plot['size_sqft']} Sq.Ft", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            
            // Handling potential null values for location
            Text("Latitude: ${widget.plot['latitude'] ?? 'N/A'}", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text("Longitude: ${widget.plot['longitude'] ?? 'N/A'}", style: const TextStyle(fontSize: 18)),
            
            const Spacer(),

            // BOOK NOW BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                // Unlocking the button: Enable only if Available and not currently loading
                onPressed: (isAvailable && !isBooking) 
                  ? bookPlot 
                  : null, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isBooking 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("BOOK NOW", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}