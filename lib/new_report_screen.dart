import 'dart:io';
// This line has been corrected.
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

class NewReportScreen extends StatefulWidget {
  const NewReportScreen({super.key});

  @override
  _NewReportScreenState createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  File? _image;
  Position? _currentPosition;
  String _statusMessage = 'Please add a photo and enable location.';
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  // --- Function to pick an image from the gallery or camera ---
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // --- Function to get the current GPS location ---
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!mounted) return; 

    if (!serviceEnabled) {
      setState(() => _statusMessage = 'Location services are disabled.');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (!mounted) return; 

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (!mounted) return; 

      if (permission == LocationPermission.denied) {
        setState(() => _statusMessage = 'Location permissions are denied.');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() => _statusMessage = 'Location permissions are permanently denied.');
      return;
    } 

    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      if (!mounted) return; 

      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      print("Error getting location: $e");
      if (!mounted) return; 
      setState(() => _statusMessage = 'Could not get location.');
    }
  }
  
  // --- Function to SUBMIT THE REPORT to your Java Backend ---
  Future<void> _submitReport() async {
    if (_image == null || _currentPosition == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_statusMessage)),
        );
      }
      return;
    }

    setState(() { _isLoading = true; });

    // CRITICAL: This is the IP for the Android Emulator
    var uri = Uri.parse("http://10.0.2.2:8080/api/v1/reports/create");

    var request = http.MultipartRequest("POST", uri);

    request.fields['userId'] = '1'; // This is hardcoded for the demo.
    request.fields['latitude'] = _currentPosition!.latitude.toString();
    request.fields['longitude'] = _currentPosition!.longitude.toString();
    request.fields['description'] = _descriptionController.text;

    var pic = await http.MultipartFile.fromPath("photo", _image!.path);
    request.files.add(pic);

    try {
      var response = await request.send();
      if (!mounted) return; 

      if (response.statusCode == 200) {
        print("Report submitted!");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted successfully!')),
        );
        //Navigator.pop(context);
      } else {
        print("Failed to submit. Status code: ${response.statusCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit report. Server error.')),
        );
      }
    } catch (e) {
      print("Error submitting report: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error connecting to the server.')),
      );
    }

    setState(() { _isLoading = false; });
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocation(); // Get location as soon as the screen loads.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Submit New Report"),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _image == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 50, color: Colors.grey[600]),
                            const SizedBox(height: 8),
                            Text("Tap to add a photo", style: TextStyle(color: Colors.grey[700])),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_image!, fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  Text(
                    _currentPosition == null
                        ? "Getting location..."
                        : "Location captured!",
                    style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: "Description (optional)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitReport, 
                icon: _isLoading 
                    ? Container(
                        width: 24,
                        height: 24,
                        padding: const EdgeInsets.all(2.0),
                        child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      ) 
                    : const Icon(Icons.send),
                label: const Text("SUBMIT REPORT"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}