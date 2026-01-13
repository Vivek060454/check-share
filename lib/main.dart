import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uni_links/uni_links.dart'; // For handling deep links
import 'package:http/http.dart' as http; // For making HTTP requests

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: HomePage.route,
      routes: {
        HomePage.route: (context) => HomePage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  static const route = '/';
  static const routeName = 'HomePage';

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _token = 'No token yet';
  String fitbitOAuthUrl = 'https://www.fitbit.com/oauth2/authorize';
  String redirectUri = 'myapp://callback';
  String clientId = '23PTQC'; // Your Fitbit Client ID
  String clientSecret = 'b19be789caaeca6b4cea28e63e7fdb4b'; // Your Fitbit Client Secret
  String? userProfile = 'User profile will appear here';
  String? activityData = 'Activity data will appear here';
  String? heartRateData = 'Heart rate data will appear here';
  String? sleepData = 'Sleep data will appear here';
  String? weightData = 'Weight data will appear here';
  String? nutritionData = 'Nutrition data will appear here';
  String? socialData = 'Social data will appear here';
  String? oxygenSaturationData = 'Oxygen saturation data will appear here';
  String? respiratoryRateData = 'Respiratory rate data will appear here';
  String? temperatureData = 'Temperature data will appear here';

  @override
  void initState() {
    super.initState();

    // Listen to deep links (callback)
    initUniLinks();
  }

  // This will listen to the callback URL (redirectUri)
  void initUniLinks() async {
    try {
      final initialLink = await getInitialLink(); // Get initial deep link if the app was launched via deep link
      if (initialLink != null) {
        _handleAuthCallback(initialLink); // Handle the URL callback immediately
      }

      // Add listener for any deep link changes (in case app was in background)
      linkStream.listen((String? link) {
        if (link != null) {
          _handleAuthCallback(link);
        }
      });
    } catch (e) {
      print('Error while handling deep link: $e');
    }
  }

  // This function is triggered when the app receives a deep link callback
  void _handleAuthCallback(String url) async {
    if (url.contains('code=')) {
      final code = Uri.parse(url).queryParameters['code'];
      if (code != null) {
        print('Authorization code received: $code');
        _exchangeCodeForToken(code);
      }
    }
  }

  // Function to exchange authorization code for an access token
  Future<void> _exchangeCodeForToken(String code) async {
    final tokenUrl = Uri.parse('https://api.fitbit.com/oauth2/token');

    final headers = {
      'Authorization': 'Basic ' + base64Encode(utf8.encode('$clientId:$clientSecret')),
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    final body = {
      'client_id': clientId,
      'client_secret': clientSecret,
      'code': code,
      'grant_type': 'authorization_code',
      'redirect_uri': redirectUri,
    };

    final response = await http.post(tokenUrl, headers: headers, body: body);

    if (response.statusCode == 200) {
      final Map<String, dynamic> tokenData = json.decode(response.body);
      final String accessToken = tokenData['access_token'];
      setState(() {
        _token = accessToken; // Update the token state
      });
      print('Access Token: $accessToken');
      _fetchUserProfile(accessToken);
      await _fetchActivityData(accessToken);
      // Fetch heart rate data
      await _fetchHeartRateData(accessToken);
      // Fetch sleep data
      await _fetchSleepData(accessToken);
      // Fetch weight data
      await _fetchWeightData(accessToken);
      // Fetch nutrition data
      await _fetchNutritionData(accessToken);
      // Fetch social data
      await _fetchSocialData(accessToken);
      // Fetch oxygen saturation data
      await _fetchOxygenSaturationData(accessToken);
      // Fetch respiratory rate data
      await _fetchRespiratoryRateData(accessToken);
      // Fetch temperature data
      await _fetchTemperatureData(accessToken);
    } else {
      print('Failed to get access token: ${response.body}');
    }
  }
  Future<void> _fetchUserProfile(String accessToken) async {
    final profileUrl = Uri.parse('https://api.fitbit.com/1/user/-/profile.json');

    final response = await http.get(profileUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final profileData = json.decode(response.body);
      setState(() {
        userProfile = 'User Profile: ${profileData['user']['fullName']}';
      });
    } else {
      print('Failed to fetch user profile: ${response.body}');
    }
  }

  // Fetch activity data
  Future<void> _fetchActivityData(String accessToken) async {
    final activityUrl = Uri.parse('https://api.fitbit.com/1/user/-/activities/date/today.json');

    final response = await http.get(activityUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final activityDataJson = json.decode(response.body);
      setState(() {
        activityData = 'Steps: ${activityDataJson['summary']['steps']}'; // Display steps data
      });
    } else {
      print('Failed to fetch activity data: ${response.body}');
    }
  }

  // Fetch heart rate data
  Future<void> _fetchHeartRateData(String accessToken) async {
    final heartRateUrl = Uri.parse('https://api.fitbit.com/1/user/-/activities/heart/date/today/1d.json');

    final response = await http.get(heartRateUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final heartRateDataJson = json.decode(response.body);
      setState(() {
        heartRateData = 'Heart Rate: ${heartRateDataJson['activities-heart'][0]['value']['restingHeartRate']} BPM';
      });
    } else {
      print('Failed to fetch heart rate data: ${response.body}');
    }
  }

  // Fetch sleep data
  Future<void> _fetchSleepData(String accessToken) async {
    final sleepUrl = Uri.parse('https://api.fitbit.com/1.2/user/-/sleep/date/today.json');

    final response = await http.get(sleepUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final sleepDataJson = json.decode(response.body);
      setState(() {
        sleepData = 'Sleep: ${sleepDataJson['sleep'][0]['duration']} minutes';
      });
    } else {
      print('Failed to fetch sleep data: ${response.body}');
    }
  }

  // Fetch weight data
  Future<void> _fetchWeightData(String accessToken) async {
    final weightUrl = Uri.parse('https://api.fitbit.com/1/user/-/body/log/weight/date/today.json');

    final response = await http.get(weightUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final weightDataJson = json.decode(response.body);
      setState(() {
        weightData = 'Weight: ${weightDataJson['weight'][0]['weight']} kg';
      });
    } else {
      print('Failed to fetch weight data: ${response.body}');
    }
  }

  // Fetch nutrition data
  Future<void> _fetchNutritionData(String accessToken) async {
    final nutritionUrl = Uri.parse('https://api.fitbit.com/1/user/-/foods/log/date/today.json');

    final response = await http.get(nutritionUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final nutritionDataJson = json.decode(response.body);
      setState(() {
        nutritionData = 'Calories: ${nutritionDataJson['foods'][0]['nf_calories']} kcal';
      });
    } else {
      print('Failed to fetch nutrition data: ${response.body}');
    }
  }

  // Fetch social data
  Future<void> _fetchSocialData(String accessToken) async {
    final socialUrl = Uri.parse('https://api.fitbit.com/1/user/-/social.json');

    final response = await http.get(socialUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final socialDataJson = json.decode(response.body);
      setState(() {
        socialData = 'Friends Count: ${socialDataJson['friends'].length}';
      });
    } else {
      print('Failed to fetch social data: ${response.body}');
    }
  }

  // Fetch oxygen saturation data
  Future<void> _fetchOxygenSaturationData(String accessToken) async {
    final oxygenSaturationUrl = Uri.parse('https://api.fitbit.com/1/user/-/oxygen-saturation/date/today.json');

    final response = await http.get(oxygenSaturationUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final oxygenSaturationDataJson = json.decode(response.body);
      setState(() {
        oxygenSaturationData = 'Oxygen Saturation: ${oxygenSaturationDataJson['oxygen-saturation'][0]['value']}';
      });
    } else {
      print('Failed to fetch oxygen saturation data: ${response.body}');
    }
  }

  // Fetch respiratory rate data
  Future<void> _fetchRespiratoryRateData(String accessToken) async {
    final respiratoryRateUrl = Uri.parse('https://api.fitbit.com/1/user/-/respiratory-rate/date/today.json');

    final response = await http.get(respiratoryRateUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final respiratoryRateDataJson = json.decode(response.body);
      setState(() {
        respiratoryRateData = 'Respiratory Rate: ${respiratoryRateDataJson['respiratory-rate'][0]['value']} breaths/min';
      });
    } else {
      print('Failed to fetch respiratory rate data: ${response.body}');
    }
  }

  // Fetch temperature data
  Future<void> _fetchTemperatureData(String accessToken) async {
    final temperatureUrl = Uri.parse('https://api.fitbit.com/1/user/-/temperature/date/today.json');

    final response = await http.get(temperatureUrl, headers: {
      'Authorization': 'Bearer $accessToken',
    });

    if (response.statusCode == 200) {
      final temperatureDataJson = json.decode(response.body);
      setState(() {
        temperatureData = 'Temperature: ${temperatureDataJson['temperature'][0]['value']} °C';
      });
    } else {
      print('Failed to fetch temperature data: ${response.body}');
    }
  }

  // Build the Fitbit OAuth URL
  String buildFitbitOAuthUrl() {
    final uri = Uri.parse(fitbitOAuthUrl).replace(queryParameters: {
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'activity heartrate sleep profile weight nutrition social oxygen_saturation respiratory_rate temperature',
    });
    return uri.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(HomePage.routeName),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                final uri = buildFitbitOAuthUrl();
                if (await canLaunch(uri)) {
                  await launch(uri); // Open the Fitbit authorization URL
                } else {
                  throw 'Could not launch $uri';
                }
              },
              child: Text('Authorize with Fitbit'),
            ),
            SizedBox(height: 20),
            Text('Access Token: $_token'),
            SizedBox(height: 20),
            Text(userProfile ?? 'Loading user profile...'),
            SizedBox(height: 20),
            Text(activityData ?? 'Loading activity data...'),
            SizedBox(height: 20),
            Text(heartRateData ?? 'Loading heart rate data...'),
            SizedBox(height: 20),
            Text(sleepData ?? 'Loading sleep data...'),
            SizedBox(height: 20),
            Text(weightData ?? 'Loading weight data...'),
            SizedBox(height: 20),
            Text(nutritionData ?? 'Loading nutrition data...'),
            SizedBox(height: 20),
            Text(socialData ?? 'Loading social data...'),
            SizedBox(height: 20),
            Text(oxygenSaturationData ?? 'Loading oxygen saturation data...'),
            SizedBox(height: 20),
            Text(respiratoryRateData ?? 'Loading respiratory rate data...'),
            SizedBox(height: 20),
            Text(temperatureData ?? 'Loading temperature data...'),   ],
        ),
      ),
    );
  }
}
