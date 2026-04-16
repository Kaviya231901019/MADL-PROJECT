import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;



void main() {
  runApp(const EventLinkApp());
}

// ✅ ADD HERE
String loggedInUserEmail = "";
String loggedInUserName = "";

// 🔥 ADD EMAIL FUNCTION HERE
Future<void> sendEmail({
  required String serviceId,
  required String templateId,
  required String userName,
  required String userEmail,
  String eventName = "",
  String date = "",
  String location = "",
  required String publicKey,
}) async {
  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  final response = await http.post(
    url,
    headers: {
      'origin': 'http://localhost',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'service_id': serviceId,
      'template_id': templateId,
      'user_id': publicKey,
      'template_params': {
        'user_name': userName,
        'email': userEmail,
        'event_name': eventName,
        'date': date,
        'location': location,
      }
    }),
  );

  if (response.statusCode == 200) {
    print("Email sent successfully");
  } else {
    print("Failed to send email");
  }
}
// ---------------- REVIEW MODEL ----------------
class Review {
  String user;   // user who submitted review
  String comment; // review text
  int rating;    // 1 to 5 stars

  Review({required this.user, required this.comment, required this.rating});
}

class AddReviewDialog extends StatefulWidget {
  final Event event;
  AddReviewDialog({required this.event});

  @override
  _AddReviewDialogState createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add Review"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _commentController,
            decoration: InputDecoration(labelText: "Comment"),
          ),
          DropdownMenu<int>(
            initialSelection: _rating,
            label: Text("Rating"),
            dropdownMenuEntries: [1,2,3,4,5].map((e) => DropdownMenuEntry(value: e, label: "$e⭐")).toList(),
            onSelected: (val) => setState(() => _rating = val ?? 5),
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.event.reviews.add(
                Review(user: "User", comment: _commentController.text, rating: _rating)
            );
            Navigator.pop(context);
          },
          child: Text("Submit"),
        )
      ],
    );
  }
}
// ---------------- EVENT MODEL ----------------

class Event {
  String name;
  String location;
  String date;
  String time;
  String duration;
  String ageLimit;
  String language;
  String category;
  String description;
  String performers;
  String rules;

  List<int> bookedSeats = [];
  List<Review> reviews = [];
  bool isFavorite = false; // ⭐ ADD THIS

  Event(
      this.name,
      this.location,
      this.date,
      this.time,
      this.duration,
      this.ageLimit,
      this.language,
      this.category,
      this.description,
      this.performers,
      this.rules,
      );
  // Step 1: Calculate average rating
  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    double sum = reviews.fold<double>(0, (prev, r) => prev + r.rating);
    return sum / reviews.length;
  }
}


// ---------------- GLOBAL LIST ----------------

List<Event> eventList = [
  Event(
    "Music Concert",
    "Chennai Open Ground",
    "Sat 28 Mar 2026",
    "4:00 PM",
    "1 hour 15 minutes",
    "10yrs +",
    "Tamil",
    "Indie, Regional",

    "Get ready to sing your heart out and vibe like never before!\n\n"
        "The Leftovers are back with a special Singalong Night.\n\n"
        "From soulful melodies to feel-good hits, this night is all about you, the crowd, and the music we love together.\n\n"
        "Join for an evening filled with music, nostalgia, and pure energy.\n\n"
        "Bring your gang, bring your voice, and create memories!\n\n"
        "Sing loud 🎤🔥",

    "The Leftovers Band\nSpecial Guests Artists",

    "1. Entry subject to organizer approval.\n"
        "2. No re-entry allowed.\n"
        "3. Security check mandatory.\n"
        "4. No outside food or drinks.\n"
        "5. No smoking or illegal substances.\n"
        "6. Maintain discipline.\n"
        "7. No video/audio recording allowed.\n"
        "8. Carry valid ID proof.\n"
        "9. Organizer can change schedule.\n"
        "10. Misbehavior leads to removal.",
  )..reviews = [
    Review(user: "Alice", comment: "Amazing concert!", rating: 5),
    Review(user: "Bob", comment: "Loved the energy 🎶", rating: 4),
    ],
  Event(
    "Dance Battle Night",
    "City Indoor Stadium, Chennai",
    "27 Mar 2026",
    "6:00 PM",
    "4 hours",
    "16+",
    "Tamil",
    "Dance",

    "This dance battle night will be full of energy and excitement.\n\n"
        "You can watch amazing dance performances and enjoy the competition.\n\n"
        "It is a fun event where dancers show their talent and creativity.\n\n"
        "Feel the beats, cheer for your favorite crew, and enjoy the night!\n\n"
        "Don’t miss this electrifying experience 💃🔥",

    "Main Judge: Rahul Verma\n"
        "Guest Performer: Sneha Reddy\n"
        "Top Dance Crews from Chennai",

    "1. Entry allowed only for people above 16 years.\n"
        "2. Do not carry water bottles inside the venue.\n"
        "3. Smoking and cigarettes are strictly not allowed.\n"
        "4. Outside food is not allowed.\n"
        "5. Follow all event rules and respect participants.\n"
        "6. Carry your ID proof for entry.\n"
        "7. Tickets must be shown at the gate.\n"
        "8. Reach at least 30 minutes early.",
  ),
  Event(
    "Tech Meetup",
    "Bangalore Hall",
    "Sun 30 Mar 2026",
    "2:00 PM",
    "3 hours",
    "15yrs +",
    "English",
    "Technology",

    "Join the biggest developer meetup.\n\n"
        "Learn about cybersecurity, AI, and real-world projects.\n\n"
        "Network with industry experts and explore opportunities.",

    "Top IT Speakers\nCybersecurity Experts",

    "1. Carry ID.\n2. Be respectful.\n3. Follow session rules.",
  ),
  Event(
    "Street Dance Show",
    "Chennai Arena",
    "29 Mar 2026",
    "7:00 PM",
    "2 hours",
    "15+",
    "Tamil",
    "Dance",

    "Experience high-energy street dance performances.\n\n"
        "Watch top crews battle with style and creativity.\n\n"
        "Feel the vibe and enjoy the electrifying atmosphere.",

    "Top Chennai Dance Crews\nGuest Judges",

    "1. Entry with valid ticket.\n"
        "2. No outside food.\n"
        "3. Maintain discipline.\n"
        "4. Follow event rules.",
  ),
  Event(
    "Food Festival",
    "Marina Beach, Chennai",
    "31 Mar 2026",
    "5:00 PM",
    "5 hours",
    "All ages",
    "Tamil & English",
    "Food",

    "Enjoy a wide variety of delicious foods.\n\n"
        "From street snacks to gourmet dishes. You can enjoy a variety of dishes,snacks and desserts.\n\n"
        "Bring your friends and explore amazing flavors.",

    "Top Chefs - will be revealed at the fest",

    "1. Entry open for all.\n"
        "2. Maintain cleanliness.\n"
        "3. Follow safety rules.\n"
        "4. No food wastage.",
  ),
];

List<Event> joinedEvents = [];

// ---------------- RECOMMENDATION LOGIC ----------------

List<Event> getRecommendedEvents() {
  if (joinedEvents.isEmpty) return [];

  // get last joined event category
  String lastCategory = joinedEvents.last.category;

  // filter events with same category
  return eventList
      .where((e) => e.category == lastCategory &&
      !joinedEvents.contains(e))
      .toList();
}

// ---------------- APP ----------------

class EventLinkApp extends StatelessWidget {
  const EventLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FirstScreen(),
    );
  }
}

// ---------------- FIRST SCREEN ----------------

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/event_bg.png", fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          Align(
            alignment: Alignment(0, -0.2),
            child: Text(
              "EVENT LINK",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Align(
            alignment: Alignment(0, 0.2),
            child: GestureDetector(
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => SignUpScreen()));
              },
              child: Text(
                "SIGN UP",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- SIGNUP ----------------

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();

  void validate() {
    if (name.text.isEmpty || email.text.isEmpty || pass.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Fill all fields ⚠️")));
      return;
    }
    // ✅ SAVE USER DATA
    loggedInUserEmail = email.text;
    loggedInUserName = name.text;

    // 🔥 SEND EMAIL
    sendEmail(
      serviceId: "service_gg9o3ik",
      templateId: "template_djl6oov",
      userName: name.text,
      userEmail: email.text,
      publicKey: "5tFxdot_yWrvucPd_",
    );

    Navigator.push(
        context, MaterialPageRoute(builder: (_) => DiscoverScreen()));
  }

  Widget field(String label, TextEditingController c,
      {bool isPass = false}) {
    return SizedBox(
      width: 260,
      child: TextField(
        controller: c,
        obscureText: isPass,
        decoration: InputDecoration(
            labelText: label,
            border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: Text("Sign Up"), backgroundColor: Colors.pinkAccent),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            field("Name", name),
            SizedBox(height: 10),
            field("Email", email),
            SizedBox(height: 10),
            field("Password", pass, isPass: true),
            SizedBox(height: 20),
            ElevatedButton(onPressed: validate, child: Text("Register"))
          ],
        ),
      ),
    );
  }
}

// ---------------- DISCOVER ----------------

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

TextEditingController searchController = TextEditingController();
class _DiscoverScreenState extends State<DiscoverScreen> {
  String selectedMood = "SELECT YOUR MOOD";
  @override
  Widget build(BuildContext context) {
    List<Event> filteredEvents = eventList.where((e) {

      bool matchSearch = e.name
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      bool matchMood = true;
      if (selectedMood == "SELECT YOUR MOOD") {
        matchMood = true;
      }

      if (selectedMood == "Happy") {
        matchMood = e.category.contains("Music") || e.category.contains("Dance");
      } else if (selectedMood == "Sad") {
        matchMood = e.category.contains("Food");
      } else if (selectedMood == "Energetic") {
        matchMood = e.category.contains("Dance");
      } else if (selectedMood == "Learning") {
        matchMood = e.category.contains("Technology");
      }

      return matchSearch && matchMood;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text("Discover Events"),
        backgroundColor: Colors.pinkAccent,
        actions: [
          IconButton(
            icon: Icon(Icons.event_available),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MyEventsScreen()));
            },
          ),
          // 🔥 ADMIN BUTTON
          IconButton(
            icon: Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminDashboardScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoriteScreen()),
              );
            },
          ),
        ],

      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<String>(
              value: selectedMood,
              items: ["SELECT YOUR MOOD", "Happy", "Sad", "Energetic", "Learning"]
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedMood = val!;
                });
              },
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search events...",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),

            // 🔥 RECOMMENDED SECTION
            if (getRecommendedEvents().isNotEmpty) ...[
              Text("Recommended for you",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),

              SizedBox(height: 10),

              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: getRecommendedEvents().length,
                  itemBuilder: (context, i) {
                    final e = getRecommendedEvents()[i];
                    return Card(
                      margin: EdgeInsets.only(right: 10),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(e.name),
                            SizedBox(height: 5),
                            Text(e.category,
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 20),
            ],

            // 🔥 ALL EVENTS
            Expanded(
              child: ListView.builder(
                itemCount: filteredEvents.length,
                itemBuilder: (context, i) {
                  final e = filteredEvents[i];
                  return Card(
                    child: ListTile(
                      title: Text(e.name),
                      subtitle: Text("${e.location} • ${e.date}"),

                      // ❤️ FAVORITE BUTTON
                      trailing: IconButton(
                        icon: Icon(
                          e.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: e.isFavorite ? Colors.red : Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            e.isFavorite = !e.isFavorite;
                          });
                        },
                      ),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(event: e),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CreateEventScreen()),
          );

          setState(() {});
        },
      ),
    );
  }
}

// ---------------- EVENT DETAILS ----------------

class EventDetailScreen extends StatelessWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.name),
        backgroundColor: Colors.pinkAccent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 16, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${getCategoryEmoji(event.category)} ${event.name}",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text("📌 About The Event"),
                    Text(event.description),
                    SizedBox(height: 15),
                    Text("🎤 Artists"),
                    Text(event.performers),
                    SizedBox(height: 15),
                    Text("📅 Date & Time"),
                    Text("${event.date} • ${event.time}"),
                    SizedBox(height: 10),
                    Text("⏱ Duration"),
                    Text(event.duration),
                    SizedBox(height: 10),
                    Text("🎯 Age Limit"),
                    Text(event.ageLimit),
                    SizedBox(height: 10),
                    Text("🌐 Language"),
                    Text(event.language),
                    SizedBox(height: 10),
                    Text("🎭 Category"),
                    Text(event.category),
                    SizedBox(height: 10),
                    Text("📍 Location"),
                    Text(event.location),
                    SizedBox(height: 15),
                    Text("📜 Terms & Conditions"),
                    Text(event.rules),
                    SizedBox(height: 15),

// ===== REVIEWS SECTION START =====
                    Text("⭐ Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),

                    ...event.reviews.map<Widget>((Review review) => Card(
                      margin: EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        title: Row(
                          children: [
                            Text(review.user),
                            SizedBox(width: 8),
                            Row(
                              children: List.generate(5, (index) {
                                return Icon(
                                  index < review.rating ? Icons.star : Icons.star_border,
                                  color: Colors.amber,
                                  size: 16,
                                );
                              }),
                            ),
                          ],
                        ),
                        subtitle: Text(review.comment),
                      ),
                    )).toList(),

                    SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AddReviewDialog(event: event),
                        );
                      },
                      child: Text("Add Review"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                      ),
                    ),
                    SizedBox(height: 120),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  bool? paymentSuccess = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SeatSelectionScreen(event: event),
                    ),
                  );

                  if (paymentSuccess == true) {
                    if (!joinedEvents.any((e) => e.name == event.name)) {
                      joinedEvents.add(event);
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              "Payment Successful 🎉 Joined ${event.name}")),
                    );
                  }
                },
                child: Text("Join Event"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- MY EVENTS ----------------

// ---------------- MY EVENTS ----------------

class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Events"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: joinedEvents.isEmpty
          ? Center(child: Text("No events joined"))
          : ListView.builder(
        itemCount: joinedEvents.length,
        itemBuilder: (context, i) {
          final e = joinedEvents[i];
          return ListTile(
            title: Text(e.name),
            subtitle: Text("${e.location} • ${e.date}"),
            trailing: Icon(Icons.qr_code),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TicketScreen(event: e),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
// ---------------- FAVORITE SCREEN ----------------
class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<Event> favorites =
    eventList.where((e) => e.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("My Favorites ❤️"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: favorites.isEmpty
          ? Center(child: Text("No favorites yet"))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, i) {
          final e = favorites[i];
          return ListTile(
            title: Text(e.name),
            subtitle: Text("${e.location} • ${e.date}"),
          );
        },
      ),
    );
  }
}
// ---------------- CREATE EVENT ----------------

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController location = TextEditingController();
  TextEditingController date = TextEditingController();
  TextEditingController time = TextEditingController();
  TextEditingController description = TextEditingController();

  void createEvent() {
    if (name.text.isEmpty ||
        location.text.isEmpty ||
        date.text.isEmpty ||
        time.text.isEmpty ||
        description.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fill all fields ⚠️")),
      );
      return;
    }

    eventList.add(
      Event(
        name.text,
        location.text,
        date.text,
        time.text,
        "1 hour",
        "10+",
        "English",
        "Custom Event",
        description.text,
        "User Created",
        "Follow rules",
      ),
    );

    Navigator.pop(context);
  }

  Widget field(String label, TextEditingController c) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: Text("Create Event"), backgroundColor: Colors.pinkAccent),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            field("Event Name", name),
            field("Location", location),
            field("Date", date),
            field("Time", time),
            field("Description", description),
            SizedBox(height: 20),
            ElevatedButton(
              style:
              ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
              onPressed: createEvent,
              child: Text("Create Event"),
            ),
          ],
        ),
      ),
    );
  }
}


String getCategoryEmoji(String category) {
  switch (category) {
    case "Indie, Regional":
    case "Music":
      return "🎵";
    case "Dance":
      return "💃";
    case "Food":
      return "🍔";
    case "Technology":
      return "🖥";
    default:
      return "🎟"; // default ticket emoji
  }
}
//-----seat selection------
class SeatSelectionScreen extends StatefulWidget {
  final Event event;

  const SeatSelectionScreen({super.key, required this.event});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {

  List<int> selectedSeats = [];
  int pricePerSeat = 200;
  int getSeatPrice(int index) {
    if (index >= 10 && index <= 14) return 500; // VIP
    if ((index >= 5 && index <= 9) || (index >= 15 && index <= 19)) return 300; // Regular
    return 150; // Economy
  }
  @override


  int totalPrice() {
    int total = 0;
    for (int seat in selectedSeats) {
      total += getSeatPrice(seat);
    }
    return total;
  }



  Widget buildSeat(int index) {
    bool isSelected = selectedSeats.contains(index);
    bool isBooked = widget.event.bookedSeats.contains(index);

    return GestureDetector(
      onTap: () {
        if (isBooked) return;

        setState(() {
          if (isSelected) {
            selectedSeats.remove(index);
          } else {
            selectedSeats.add(index);
          }
        });
      },
      child: Container(
        margin: EdgeInsets.all(6),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isBooked
              ? Colors.red
              : isSelected
              ? Colors.green
              : Colors.grey[300],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${index + 1}", style: TextStyle(fontSize: 12)),
            Text("₹${getSeatPrice(index)}", style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void goToPayment() async {
    if (selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Select at least one seat ⚠️")),
      );
      return;
    }

    // 🔥 CONFIRMATION POPUP
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirm Booking"),
          content: Text(
              "Are you sure you want to proceed with payment?\n\nSeats: ${selectedSeats.length}\nTotal: ₹${totalPrice()}"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent),
              onPressed: () => Navigator.pop(context, true),
              child: Text("Confirm"),
            ),
          ],
        );
      },
    );

    // 🔥 IF CONFIRMED → GO TO PAYMENT
    if (confirm == true) {
      goToPaymentScreen();
    }
  }


  // ✅ PAYMENT FUNCTION (THIS WAS MISSING EARLIER)
  void goToPaymentScreen() async {
    bool? success = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(event: widget.event),
      ),
    );

    if (success == true) {
      widget.event.bookedSeats.addAll(selectedSeats);

      widget.event.bookedSeats =
          widget.event.bookedSeats.toSet().toList();

      if (!joinedEvents.any((e) => e.name == widget.event.name)) {
        joinedEvents.add(widget.event);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Seats booked 🎉")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select Seats"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Column(
        children: [

          SizedBox(height: 20),

          Text(
            "Select Your Seats",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),

          Text(
            "VIP ₹500 | Regular ₹300 | Economy ₹150",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 10),

          SizedBox(height: 10),

          // legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(children: [
                Container(width: 12, height: 12, color: Colors.green),
                SizedBox(width: 5),
                Text("Selected"),
              ]),
              Row(children: [
                Container(width: 12, height: 12, color: Colors.red),
                SizedBox(width: 5),
                Text("Booked"),
              ]),
              Row(children: [
                Container(width: 12, height: 12, color: Colors.grey),
                SizedBox(width: 5),
                Text("Available"),
              ]),
            ],
          ),

          SizedBox(height: 20),

          // seat grid
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
              ),
              itemCount: 25,
              itemBuilder: (context, index) {
                return buildSeat(index);
              },
            ),
          ),

          // bottom section
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [

                Text(
                  "Total Price: ₹${totalPrice()}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                Text(
                  "Seats: ${selectedSeats.length}    Total: ₹${totalPrice()}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                  ),
                  onPressed: goToPayment,
                  child: Text("Proceed to Payment"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ---------------- ADMIN DASHBOARD ----------------

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  String getMostPopularEvent() {
    return "Food Festival\nDance Battle Night";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("User Dashboard"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // 🔥 TOTAL EVENTS
            Card(
              child: ListTile(
                title: Text("Total Events"),
                trailing: Text("${eventList.length}"),
              ),
            ),

            SizedBox(height: 10),

            // 🔥 TOTAL USERS JOINED
            Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Joined Events",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),

                    if (joinedEvents.isEmpty)
                      Text("No events joined")
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: joinedEvents.map((e) {
                          return Text("• ${e.name}");
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 10),

            // 🔥 MOST POPULAR EVENT
            Card(
              child: ListTile(
                title: Text("Most Popular Event"),
                subtitle: Text(getMostPopularEvent()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- PAYMENT SCREEN ----------------

class PaymentScreen extends StatefulWidget {
  final Event event;

  const PaymentScreen({super.key, required this.event});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "UPI";

  void processPayment() {

    // 🔥 STEP 1: SHOW LOADING
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: CircularProgressIndicator(),
      ),
    );

    // ⏳ STEP 2: WAIT (simulate payment)
    Future.delayed(Duration(seconds: 2), () {

      Navigator.pop(context); // close loading

      // 🔥 STEP 3: GO TO SUCCESS SCREEN
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(event: widget.event),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: Text("Payment"), backgroundColor: Colors.pinkAccent),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Pay for ${widget.event.name}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            RadioListTile(
              title: Text("UPI"),
              value: "UPI",
              groupValue: selectedMethod,
              onChanged: (val) {
                setState(() => selectedMethod = val!);
              },
            ),
            RadioListTile(
              title: Text("Card"),
              value: "Card",
              groupValue: selectedMethod,
              onChanged: (val) {
                setState(() => selectedMethod = val!);
              },
            ),
            RadioListTile(
              title: Text("Net Banking"),
              value: "NetBanking",
              groupValue: selectedMethod,
              onChanged: (val) {
                setState(() => selectedMethod = val!);
              },
            ),
            SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                padding:
                EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              onPressed: processPayment,
              child: Text("Pay Now"),
            )
          ],
        ),
      ),
    );
  }
}

class TicketScreen extends StatelessWidget {
  final Event event;

  const TicketScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    String qrData =
        "${event.name} | ${event.date} | ${event.time} | ${event.location}";

    return Scaffold(
      appBar: AppBar(
        title: Text("Your Ticket"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(event.name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

            SizedBox(height: 20),

            // 🔥 QR CODE
            QrImageView(
              data: qrData,
              size: 200,
            ),

            SizedBox(height: 20),

            Text("${event.date} • ${event.time}"),
            Text(event.location),

            SizedBox(height: 30),

            Text("Show this QR at entry 🎟",
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class PaymentSuccessScreen extends StatelessWidget {
  final Event event;

  const PaymentSuccessScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(Icons.check_circle, color: Colors.green, size: 90),

            SizedBox(height: 20),

            Text(
              "Payment Successful 🎉",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 10),

            Text(
              "You have joined ${event.name}",
              style: TextStyle(fontSize: 16),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
              ),
              onPressed: () {
                Navigator.pop(context); // close success screen
                Navigator.pop(context, true); // go back & mark success
              },
              child: Text("View Ticket"),
            )
          ],
        ),
      ),
    );
  }
}







