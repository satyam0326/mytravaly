import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// optional, ya Hotel class niche likhi hai use kar le

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Hotel> _hotels = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchHotels();
  }

  Future<void> fetchHotels({String query = ''}) async {
    setState(() => _isLoading = true);
    final url = Uri.parse(
      'https://api.mytravaly.com/public/v1/hotels${query.isNotEmpty ? '?search=$query' : ''}',
    );

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer 71523fdd8d26f585315b4233e39d9263'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List hotelsList = data['data'] ?? [];
        setState(() {
          _hotels = hotelsList.map((e) => Hotel.fromJson(e)).toList();
        });
      } else {
        throw Exception('Failed to fetch hotels');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _searchHotels() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Navigator.pushNamed(context, '/search', arguments: query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hotel Explorer 🏨"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by hotel name, city, or country...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchHotels,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _hotels.isEmpty
                ? const Center(child: Text("No hotels found"))
                : ListView.builder(
                    itemCount: _hotels.length,
                    itemBuilder: (context, index) {
                      final hotel = _hotels[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: ListTile(
                          leading: const Icon(Icons.hotel, size: 32),
                          title: Text(
                            hotel.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${hotel.city}, ${hotel.state}, ${hotel.country}",
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class Hotel {
  final int id;
  final String name;
  final String city;
  final String state;
  final String country;

  Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      city: json['city'] ?? 'Unknown',
      state: json['state'] ?? 'Unknown',
      country: json['country'] ?? 'Unknown',
    );
  }
}
