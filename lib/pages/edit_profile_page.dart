import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> passengerData;

  const EditProfilePage({super.key, required this.passengerData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _userController;
  late TextEditingController _ageController;
  late String _gender;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _userController = TextEditingController(
      text: widget.passengerData['username'],
    );
    _ageController = TextEditingController(
      text: widget.passengerData['age'].toString(),
    );
    _gender = widget.passengerData['gender'];
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;

    try {
      await supabase
          .from('passengers')
          .update({
            'username': _userController.text,
            'age': int.parse(_ageController.text),
            'gender': _gender,
          })
          .eq('id', widget.passengerData['id']); // Update only this passenger

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );

      // Return to ProfilePage with a value to signal a refresh is needed
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Update failed: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _userController,
            decoration: const InputDecoration(labelText: "Username"),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _ageController,
            decoration: const InputDecoration(labelText: "Age"),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: "Gender"),
            items: ['Male', 'Female', 'Other'].map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (val) => setState(() => _gender = val!),
          ),
          const SizedBox(height: 30),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _updateProfile,
                  child: const Text("Save Changes"),
                ),
        ],
      ),
    );
  }
}
