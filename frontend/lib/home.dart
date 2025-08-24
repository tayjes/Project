import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'apikey.dart';
import 'login.dart';
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _advancedDrawerController = AdvancedDrawerController();

  List<Map<String, dynamic>> files = [];
  bool loading = false;
  bool uploadInProgress = false;
  bool downloadInProgress = false;

  @override
  void initState() {
    super.initState();
    refreshFiles();
  }

  Future<void> refreshFiles() async {
    setState(() => loading = true);
    try {
      files = await fetchFilesList();
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('Authentication failed')) {
          // Token expired, redirect to login
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginScreen()),
                (route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Failed to fetch files: $e"))
          );
        }
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> uploadFileFAB() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      setState(() => uploadInProgress = true);
      try {
        final ok = await uploadFile(File(result.files.single.path!));
        if (ok) {
          await refreshFiles();
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Uploaded!")));
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Upload failed.")));
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Upload error: $e")));
        }
      } finally {
        if (mounted) setState(() => uploadInProgress = false);
      }
    }
  }

  Future<void> onTapFile(Map<String, dynamic> fileInfo) async {
    setState(() => downloadInProgress = true);
    try {
      File file = await downloadFile(fileInfo['filename']);
      await OpenFile.open(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to open/download file: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => downloadInProgress = false);
    }
  }

  IconData getFileIcon(String type) {
    final lowerType = type.toLowerCase();
    if (lowerType.contains("pdf")) return Icons.picture_as_pdf;
    if (lowerType.contains("image")) return Icons.image;
    if (lowerType.contains("video")) return Icons.videocam;
    if (lowerType.contains("audio")) return Icons.audiotrack;
    return Icons.insert_drive_file;
  }

  Color getFileColor(String type) {
    final lowerType = type.toLowerCase();
    if (lowerType.contains("pdf")) return Colors.redAccent;
    if (lowerType.contains("image")) return Colors.blueAccent;
    if (lowerType.contains("video")) return Colors.deepPurpleAccent;
    if (lowerType.contains("audio")) return Colors.green;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return AdvancedDrawer(
      backdropColor: Colors.blueGrey.shade900,
      controller: _advancedDrawerController,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      animateChildDecoration: true,
      rtlOpening: false,
      disabledGestures: false,
      childDecoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      drawer: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: ListTileTheme(
            textColor: Colors.white,
            iconColor: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.cloud, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'My Cloud',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                ListTile(
                  onTap: () {},
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                ),
                ListTile(
                  onTap: () {},
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                ),
                const Spacer(),
                ListTile(
                  onTap:(){
                    _showLogoutDialog(context);
                  },
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                ),
              ],
            ),
          ),
        ),
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              height: double.infinity,
              width: double.infinity,
              color: Colors.black,
            ),
            loading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      floating: true,
                      backgroundColor: Colors.black,
                      expandedHeight: 65,
                      actions: [
                        GestureDetector(
                          onTap: refreshFiles,
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.greenAccent,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                      leading: IconButton(
                        onPressed: () {
                          _advancedDrawerController.showDrawer();
                        },
                        icon: const Icon(Icons.menu, color: Colors.greenAccent),
                      ),
                      flexibleSpace: const FlexibleSpaceBar(
                        title: Text(
                          "OWL AI Cloud APP",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        centerTitle: true,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(8),
                      sliver:
                          files.isEmpty
                              ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    'No files available',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )
                              : SliverList(
                                delegate: SliverChildBuilderDelegate((
                                  ctx,
                                  idx,
                                ) {
                                  final file = files[idx];
                                  final type = file['type'] ?? '';
                                  return Card(
                                    elevation: 5,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 4,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: getFileColor(
                                          type,
                                        ).withOpacity(0.2),
                                        child: Icon(
                                          getFileIcon(type),
                                          color: getFileColor(type),
                                        ),
                                      ),
                                      title: Text(
                                        file['filename'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        type.toUpperCase(),
                                        style: TextStyle(
                                          color: getFileColor(type),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      onTap: () => onTapFile(file),
                                    ),
                                  );
                                }, childCount: files.length),
                              ),
                    ),
                  ],
                ),
            if (uploadInProgress)
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: true,
                  child: Container(
                    color: Colors.black.withOpacity(0.45),
                    child: const Center(child: _UploadDialog()),
                  ),
                ),
              ),
            if (downloadInProgress)
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: true,
                  child: Container(
                    color: Colors.black.withOpacity(0.45),
                    child: const Center(child: _DownloadDialog()),
                  ),
                ),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.lightBlueAccent,
          onPressed: uploadFileFAB,
          child: const Icon(Icons.add, size: 30, color: Colors.white),
        ),
      ),
    );
  }
}

class _UploadDialog extends StatelessWidget {
  const _UploadDialog();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Lottie.asset("assets/Loading animation blue.json"),
    );
  }
}

class _DownloadDialog extends StatelessWidget {
  const _DownloadDialog();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Lottie.asset("assets/Sandy Loading.json"),
    );
  }
}

void _showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text("Confirm Logout"),
      content: const Text("Are you sure you want to log out?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context); // Close dialog


            // Navigate back to login screen
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => LoginScreen()),
                  (route) => false,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Logged out successfully")),
            );
          },
          child: const Text("Logout", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}
