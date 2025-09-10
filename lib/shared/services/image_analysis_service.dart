import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';

class ImageAnalysisService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  
  Future<Map<String, dynamic>> analyzeImage(File imageFile) async {
    try {
      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      // Prepare the request
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer ${AppConstants.openAIApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-4-vision-preview',
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': _getKeralaPrompt(),
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
              ],
            },
          ],
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        // Parse the JSON response from AI
        final analysisResult = jsonDecode(content);
        return analysisResult;
      } else {
        throw Exception('AI API request failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error in image analysis: $e');
      // Return fallback analysis
      return _getFallbackAnalysis();
    }
  }

  String _getKeralaPrompt() {
    return '''
You are an image-analysis assistant for a Kerala-themed social app.

Task:
- Analyze the uploaded image.
- Identify the location, objects, scenery, or activities shown.
- Provide a short caption describing the image.
- Generate hashtags related to the image (maximum 10 hashtags).
- Ensure hashtags are relevant to Kerala's culture, nature, traditions, festivals, and local attractions.

Style:
- Use a friendly, engaging tone.
- Reflect Kerala's natural beauty, traditions, and culture.
- Avoid generic captions; tailor them based on what's seen in the image.

Examples of objects/scenes to recognize:
- Kathakali performance
- Snake boat race (Vallamkali)
- Backwaters and houseboats
- Coconut groves and palm trees
- Traditional Kerala temple architecture
- Festivals like Onam, Vishu
- Spices, seafood, local markets
- Hill stations like Munnar, Wayanad
- Traditional Kerala homes with sloped roofs
- Ayurvedic treatments and spices
- Traditional fishing nets (Chinese fishing nets)
- Kerala cuisine and banana leaves
- Traditional art forms and crafts

Output format (JSON only):
{
  "caption": "A scenic view of Kerala's backwaters as the golden sunset reflects on the waters.",
  "hashtags": ["#KeralaBackwaters", "#NatureLovers", "#Houseboat", "#ExploreKerala", "#SunsetViews", "#TravelGram", "#IndianParadise", "#CoconutGroves", "#PeacefulPlaces", "#Wanderlust"],
  "location": "Kerala Backwaters",
  "category": "nature",
  "cultural_elements": ["backwaters", "sunset", "nature"],
  "confidence": 0.9
}

Important:
- If the image is unclear, provide a probable guess with lower confidence.
- Always include at least one Kerala-specific hashtag.
- Avoid creating irrelevant or exaggerated captions.
- Return only valid JSON format.
''';
  }

  Map<String, dynamic> _getFallbackAnalysis() {
    return {
      'caption': 'A beautiful moment captured in God\'s Own Country! ✨',
      'hashtags': [
        '#Kerala',
        '#GodsOwnCountry',
        '#IncredibleIndia',
        '#NatureLovers',
        '#ExploreKerala',
        '#TravelGram',
        '#Photography',
        '#IndianCulture'
      ],
      'location': 'Kerala, India',
      'category': 'general',
      'cultural_elements': ['kerala', 'nature'],
      'confidence': 0.5
    };
  }

  Future<List<String>> getSuggestedHashtags(String caption) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer ${AppConstants.openAIApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': '''
Generate 8-10 relevant hashtags for this Kerala tourism post caption: "$caption"

Focus on:
- Kerala-specific locations and attractions
- Cultural elements
- Nature and scenery
- Travel and tourism
- Local traditions

Return as JSON array: ["#hashtag1", "#hashtag2", ...]
''',
            },
          ],
          'max_tokens': 150,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        final hashtags = List<String>.from(jsonDecode(content));
        return hashtags;
      }
    } catch (e) {
      debugPrint('Error generating hashtags: $e');
    }

    // Return default Kerala hashtags
    return [
      '#Kerala',
      '#GodsOwnCountry',
      '#IncredibleIndia',
      '#ExploreKerala',
      '#KeralaTravel',
      '#NatureLovers',
      '#TravelGram',
      '#Photography'
    ];
  }

  Future<String> enhanceCaption(String originalCaption) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer ${AppConstants.openAIApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': '''
Enhance this Kerala tourism caption to make it more engaging and culturally relevant:
"$originalCaption"

Guidelines:
- Keep the original meaning
- Add Kerala cultural context if appropriate
- Make it more poetic and engaging
- Maximum 2-3 sentences
- Include emotional connection
- Maintain authenticity

Return only the enhanced caption text.
''',
            },
          ],
          'max_tokens': 100,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      }
    } catch (e) {
      debugPrint('Error enhancing caption: $e');
    }

    return originalCaption; // Return original if enhancement fails
  }
}
