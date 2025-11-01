import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SearchResultsScreen extends StatefulWidget {
  final String query;
  const SearchResultsScreen({super.key, required this.query});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  List<dynamic> hotels = [];
  bool isLoading = true;
  bool hasError = false;
  int currentPage = 1;
  final int perPage = 10;
  bool isLastPage = false;

  // ✅ Dummy fallback data
  final List<Map<String, dynamic>> dummyHotels = [
    {
      "name": "Taj Palace Hotel",
      "city": "New Delhi",
      "country": "India",
      "price": 8500,
      "rating": 4.7,
      "image":
          "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0b/f5/93/9e/taj-palace-new-delhi.jpg",
    },
    {
      "name": "The Oberoi Mumbai",
      "city": "Mumbai",
      "country": "India",
      "price": 9200,
      "rating": 4.8,
      "image":
          "https://media.cntraveller.in/wp-content/uploads/2018/12/OberoiMumbai-1366x768.jpg",
    },
    {
      "name": "Leela Palace",
      "city": "Bangalore",
      "country": "India",
      "price": 7800,
      "rating": 4.6,
      "image":
          "https://cf.bstatic.com/xdata/images/hotel/max1024x768/338197999.jpg?k=86a6a1d12c40c17f7f30a40830c8e9a690d31a0e4f83bb8d882f5d21c5b4ef62&o=&hp=1",
    },
    {
      "name": "ITC Maurya",
      "city": "Delhi",
      "country": "India",
      "price": 7000,
      "rating": 4.5,
      "image":
          "https://cf.bstatic.com/xdata/images/hotel/max1024x768/296424087.jpg?k=2c1b891e2f2d429e79ee994f90ff517a62db46c94a9137b05ec92a7a72f89ec0&o=&hp=1",
    },
    {
      "name": "Marriott Resort Goa",
      "city": "Goa",
      "country": "India",
      "price": 10500,
      "rating": 4.9,
      "image":
          "https://cf.bstatic.com/xdata/images/hotel/max1024x768/368802015.jpg?k=ccf21ccbcf3cfcebc71bdf61ec35c5bbfe9e4c418c1a8b34bda603bb2c0e0e2d&o=&hp=1",
    },
  ];

  @override
  void initState() {
    super.initState();
    fetchHotels();
  }

  Future<void> fetchHotels() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await http.get(
        Uri.parse(
          "https://api.mytravaly.com/public/v1/hotels?search=${widget.query}&page=$currentPage",
        ),
        headers: {'Authorization': 'Bearer 71523fdd8d26f585315b4233e39d9263'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        List<dynamic>? apiData = data["data"];
        if (apiData != null && apiData.isNotEmpty) {
          // ✅ API returned data
          setState(() {
            hotels.addAll(apiData);
            isLastPage = apiData.length < perPage;
            isLoading = false;
          });
        } else {
          // ✅ Empty API response → use dummy data
          setState(() {
            hotels = dummyHotels;
            isLastPage = true;
            isLoading = false;
          });
        }
      } else {
        // ✅ API Error → fallback to dummy
        setState(() {
          hotels = dummyHotels;
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      // ✅ Network or parsing error → dummy
      setState(() {
        hotels = dummyHotels;
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> loadMore() async {
    if (isLastPage) return;
    currentPage++;
    await fetchHotels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Results for "${widget.query}"'),
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hotels.isEmpty
          ? const Center(child: Text("No hotels found"))
          : ListView.builder(
              itemCount: hotels.length + (isLastPage ? 0 : 1),
              itemBuilder: (context, index) {
                if (index == hotels.length && !isLastPage) {
                  return Center(
                    child: ElevatedButton(
                      onPressed: loadMore,
                      child: const Text("Load More"),
                    ),
                  );
                }

                final hotel = hotels[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        hotel["image"] ?? "https://via.placeholder.com/150",
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      hotel["name"] ?? "Unknown Hotel",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${hotel["city"] ?? ''}, ${hotel["country"] ?? ''}\n⭐ ${hotel["rating"] ?? "N/A"} | ₹${hotel["price"] ?? "-"} per night",
                    ),
                  ),
                );
              },
            ),
    );
  }
}
