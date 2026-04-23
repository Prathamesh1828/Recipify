import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens YouTube search results for the given recipe title.
Future<void> openYoutube(String? title, BuildContext context) async {
  if (title == null || title.trim().isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open YouTube")),
      );
    }
    return;
  }

  Uri url;

  // Debug test case requested
  if (title.toLowerCase() == "test") {
    url = Uri.parse("https://youtube.com");
  } else {
    final query = Uri.encodeComponent('${title.trim()} recipe');
    url = Uri.parse("https://www.youtube.com/results?search_query=$query");
  }

  // Debugging support
  debugPrint("Attempting to launch: ${url.toString()}");

  try {
    final success = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open YouTube")),
      );
    }
  } catch (e) {
    debugPrint("Launch Error: $e");
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open YouTube")),
      );
    }
  }
}
