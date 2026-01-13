import 'dart:convert';
import 'dart:async';
import 'package:checkshare/jdbnf.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:uni_links/uni_links.dart';

class HomePage extends StatefulWidget {
  HomePage({Key? key}) : super(key: key);

  static const route = '/';
  static const routename = 'HomePage';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  StreamSubscription? _linkSubscription;
  String _oauthCode = 'No OAuth Code yet';
  String _token = 'No token generated yet';

  @override
  void initState() {
    super.initState();
    _initDeepLinkListener();
  }

  // Listen for deep links (OAuth callback)
  Future<void> _initDeepLinkListener() async {
    _linkSubscription = linkStream.listen((String? link) {
      if (link != null && link.contains('code=')) {
        final code = Uri.parse(link).queryParameters['code'];
        setState(() {
          _oauthCode = code ?? 'No code found';
        });
        _exchangeCodeForToken(code!);
      }
    });
  }

  // Exchange authorization code for access token
  Future<void> _exchangeCodeForToken(String authCode) async {
    final url = Uri.parse('https://api.fitbit.com/oauth2/token');

    final body = {
      'client_id': Strings.fitbitClientID,
      'client_secret':Strings.fitbitClientSecret,
      'code': authCode,
      'grant_type': 'authorization_code',
      'redirect_uri': 'myapp://callback', // Your redirect URI
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final accessToken = responseData['access_token'];
        final refreshToken = responseData['refresh_token'];

        setState(() {
          _token = 'Access Token: $accessToken\nRefresh Token: $refreshToken';
        });

        print("Access Token: $accessToken");
        print("Refresh Token: $refreshToken");
      } else {
        print("Failed to exchange code for token. Status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error during token exchange: $e");
    }
  }

  // Start the OAuth flow by opening the authorization URL in the browser
  Future<void> _startOAuth() async {
    final String authorizationUrl =
        'https://www.fitbit.com/oauth2/authorize?response_type=code&client_id=23PTQC&redirect_uri=myapp://callback';

    // Use url_launcher to open the authorization URL in the browser
    if (await canLaunch(authorizationUrl)) {
      await launch(authorizationUrl);
    } else {
      throw 'Could not launch $authorizationUrl';
    }
  }

  @override
  void dispose() {
    super.dispose();
    _linkSubscription?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Fitbit OAuth Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _startOAuth,
              child: Text('Start OAuth Authorization'),
            ),
            SizedBox(height: 20),
            Text('OAuth Code: $_oauthCode'),
            SizedBox(height: 20),
            Text('Generated Token: $_token'),
          ],
        ),
      ),
    );
  }
}

