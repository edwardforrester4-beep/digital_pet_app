import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int _energyLevel = 100; // New: Energy state (0-100)

  final TextEditingController _nameController = TextEditingController();
  Timer? _hungerTimer;
  DateTime? _winStartTime;

  @override
  void initState() {
    super.initState();

    // Auto-increasing hunger every 30 seconds
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel = _clamp(hungerLevel + 5);
      });
      _checkGameStatus();
    });
  }
void _resetGame() {
  setState(() {
    petName = "Your Pet";
    happinessLevel = 50;
    hungerLevel = 50;
    _energyLevel = 100;
    _winStartTime = null;
    _nameController.clear();
  });
}

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _playWithPet() {
    // Optional: Prevent play if energy too low
    if (_energyLevel < 10) {
      _showDialog("Too Tired 😴", "Your pet needs more energy to play!");
      return;
    }

    setState(() {
      happinessLevel = _clamp(happinessLevel + 10);
      hungerLevel = _clamp(hungerLevel + 5);
    });

    _updateEnergy(change: -15); 
    _checkGameStatus();
  }

  void _feedPet() {
    setState(() {
      hungerLevel = _clamp(hungerLevel - 10);

      if (hungerLevel < 30) {
        happinessLevel = _clamp(happinessLevel - 20);
      } else {
        happinessLevel = _clamp(happinessLevel + 10);
      }
    });

    _updateEnergy(change: 15); 
    _checkGameStatus();
  }

  void _updateEnergy({int change = 0}) {
    setState(() {
      _energyLevel = (_energyLevel + change).clamp(0, 100);
    });
  }

  int _clamp(int value) {
    return value.clamp(0, 100);
  }

  Color _moodColor(int happiness) {
    if (happiness > 70) {
      return Colors.green;
    } else if (happiness >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _petMood() {
    if (happinessLevel > 70) {
      return "Happy 😄";
    } else if (happinessLevel >= 30) {
      return "Neutral 😐";
    } else {
      return "Unhappy 😢";
    }
  }

  void _checkGameStatus() {
    // LOSS condition
    if (happinessLevel == 0 || hungerLevel == 100) {
      _showDialog("Game Over 😢", "Your pet can no longer continue.");
      return;
    }

    // WIN condition
    if (happinessLevel > 80) {
      _winStartTime ??= DateTime.now();

      if (DateTime.now().difference(_winStartTime!).inMinutes >= 3) {
        _showDialog("You Win 🎉", "Your pet is thriving!");
      }
    } else {
      _winStartTime = null;
    }
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Name input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Enter pet name",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = _nameController.text;
                  });
                },
                child: const Text("Set Pet Name"),
              ),

              const SizedBox(height: 20),

              // Pet image with dynamic color
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/pet_image.png',
                  height: 200,
                ),
              ),

              const SizedBox(height: 10),

              // Mood indicator
              Text(
                _petMood(),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // Stats
              Text("Name: $petName", style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text("Happiness Level: $happinessLevel", style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text("Hunger Level: $hungerLevel", style: const TextStyle(fontSize: 20)),

              const SizedBox(height: 12),

              // Energy Bar
              Text("Energy Level", style: const TextStyle(fontSize: 18)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                child: LinearProgressIndicator(
                  value: _energyLevel / 100,
                  minHeight: 15,
                  backgroundColor: Colors.grey[300],
                  color: _energyLevel > 70
                      ? Colors.green
                      : _energyLevel >= 30
                          ? Colors.yellow
                          : Colors.red,
                ),
              ),

              const SizedBox(height: 30),

              // Buttons
              ElevatedButton(
                onPressed: _playWithPet,
                child: const Text("Play with Your Pet"),
              ),

              const SizedBox(height: 12),
            const SizedBox(height: 12),


              ElevatedButton(
                onPressed: _feedPet,
                child: const Text("Feed Your Pet"),
              ),
              ElevatedButton(
  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
  onPressed: _resetGame,
  child: const Text("Reset Game"),
),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
