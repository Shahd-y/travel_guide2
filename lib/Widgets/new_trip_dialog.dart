import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../Services/api_client.dart';

class NewTripDialog extends StatefulWidget {
  final Future<void> Function(
    String name,
    String location, {
    String? image,
    required DateTime startDate,
    required DateTime endDate,
  })
  onCreate;

  const NewTripDialog({super.key, required this.onCreate});

  @override
  State<NewTripDialog> createState() => _NewTripDialogState();
}

class _NewTripDialogState extends State<NewTripDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedMedia;
  bool _isVideo = false;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  //  فتح المعرض
  void _showMediaPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Upload Media",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              //  اختيار صورة
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.photo_library,
                    color: Colors.deepOrangeAccent,
                  ),
                ),
                title: const Text(
                  "Upload Photo",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("Choose a photo from gallery"),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    setState(() {
                      _selectedMedia = image;
                      _isVideo = false;
                    });
                  }
                },
              ),

              const Divider(),

              //  اختيار فيديو
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.video_library,
                    color: Colors.deepOrangeAccent,
                  ),
                ),
                title: const Text(
                  "Upload Video",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("Choose a video from gallery"),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? video = await _picker.pickVideo(
                    source: ImageSource.gallery,
                  );
                  if (video != null) {
                    setState(() {
                      _selectedMedia = video;
                      _isVideo = true;
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  //  اختيار التاريخ
  Future<void> _pickDate({required bool isStart}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.deepOrangeAccent,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Create New Trip",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            //  Trip Name
            TextField(
              controller: _nameController,
              cursorColor: Colors.deepOrangeAccent,
              decoration: const InputDecoration(
                labelText: "Trip Name",
                labelStyle: TextStyle(color: Colors.black), //  أسود بالبداية
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.deepOrangeAccent,
                  ), //  برتقالي عند الضغط
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black), //  أسود بالبداية
                ),
                floatingLabelStyle: TextStyle(
                  color: Colors.deepOrangeAccent,
                ), //  برتقالي لما يطير للأعلى
              ),
            ),
            const SizedBox(height: 12),

            //  Location
            TextField(
              controller: _locationController,
              cursorColor: Colors.deepOrangeAccent, //
              decoration: const InputDecoration(
                labelText: "Location",
                labelStyle: TextStyle(color: Colors.black), //  أسود بالبداية
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.deepOrangeAccent,
                  ), //  برتقالي عند الضغط
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black), //  أسود بالبداية
                ),
                floatingLabelStyle: TextStyle(
                  color: Colors.deepOrangeAccent,
                ), //  برتقالي لما يطير للأعلى
              ),
            ),
            const SizedBox(height: 20),

            //  زر Upload
            Center(
              child: ElevatedButton.icon(
                onPressed: _showMediaPicker,
                icon: const Icon(Icons.photo_library, color: Colors.white),
                label: const Text(
                  "Upload Photo/Video",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            //  معاينة الميديا
            Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _selectedMedia != null && !_isVideo
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_selectedMedia!.path),
                          fit: BoxFit.cover,
                        ),
                      )
                    : _selectedMedia != null && _isVideo
                    ? const Center(
                        child: Icon(
                          Icons.videocam,
                          size: 50,
                          color: Colors.deepOrangeAccent,
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            //  Start Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _startDate == null
                    ? "Start Date & Time"
                    : "Start: ${_startDate!.day}/${_startDate!.month}/${_startDate!.year}",
              ),
              trailing: const Icon(
                Icons.calendar_today,
                color: Colors.deepOrangeAccent,
              ),
              onTap: () => _pickDate(isStart: true),
            ),

            //  End Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _endDate == null
                    ? "End Date & Time"
                    : "End: ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}",
              ),
              trailing: const Icon(
                Icons.calendar_today,
                color: Colors.deepOrangeAccent,
              ),
              onTap: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 20),

            //  Cancel & Create
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.deepOrangeAccent),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : () async {
                    if (_nameController.text.isEmpty ||
                        _locationController.text.isEmpty ||
                        _startDate == null ||
                        _endDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all fields"),
                          backgroundColor: Colors.deepOrangeAccent,
                        ),
                      );
                      return;
                    }

                    setState(() => _isSubmitting = true);
                    try {
                      await widget.onCreate(
                        _nameController.text.trim(),
                        _locationController.text.trim(),
                        image: _selectedMedia?.path,
                        startDate: _startDate!,
                        endDate: _endDate!,
                      );
                      if (mounted) Navigator.pop(context);
                    } catch (error) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(apiErrorMessage(error)),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => _isSubmitting = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Create",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
