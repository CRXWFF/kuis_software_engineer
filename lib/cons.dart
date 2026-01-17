import 'package:flutter_dotenv/flutter_dotenv.dart';

final apiKey = dotenv.env['API_TOKEN'] ?? '';
String baseUrl = 'https://quizapi.io/api/v1/questions';
