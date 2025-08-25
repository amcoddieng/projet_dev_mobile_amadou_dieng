import 'dart:convert';
import 'package:http/http.dart' as http;

class DonneesMeteo {
  final double temperature;
  final String nomVille;
  final String pays;

  DonneesMeteo({
    required this.temperature,
    required this.nomVille,
    required this.pays,
  });
}

class ServiceMeteo {
  static const String cleApi = '6e08ba4f777fbf746b588f0065a1e2d9';
  static const String urlBase = 'https://api.openweathermap.org/data/2.5/weather';

  static Future<DonneesMeteo?> obtenirDonneesMeteo(double latitude, double longitude) async {
    try {
      print('🌡️ Requête météo pour : $latitude, $longitude');
      
      final url = '$urlBase?lat=$latitude&lon=$longitude&appid=$cleApi&units=metric';
      print('🌐 URL : $url');
      
      final reponse = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'FlutterTodoApp/1.0',
        },
      ).timeout(const Duration(seconds: 10));

      print('📡 Statut de la réponse API météo : ${reponse.statusCode}');
      print('📄 Corps de la réponse API météo : ${reponse.body}');

      if (reponse.statusCode == 200) {
        final donnees = jsonDecode(reponse.body);
        final meteo = DonneesMeteo(
          temperature: donnees['main']['temp'].toDouble(),
          nomVille: donnees['name'],
          pays: donnees['sys']['country'],
        );
        print('🌡️ Données météo obtenues : ${meteo.nomVille}, ${meteo.temperature}°C');
        return meteo;
      } else {
        print('❌ Erreur API : ${reponse.statusCode} - ${reponse.body}');
        return null;
      }
    } catch (e) {
      print('💥 Erreur du service météo : $e');
      return null;
    }
  }

  static Future<DonneesMeteo?> obtenirDonneesMeteoParVille({String ville = 'Paris'}) async {
    try {
      print('🏙️ Requête météo pour la ville : $ville');
      
      final url = '$urlBase?q=$ville&appid=$cleApi&units=metric';
      print('🌐 URL : $url');
      
      final reponse = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'FlutterTodoApp/1.0',
        },
      ).timeout(const Duration(seconds: 10));

      print('📡 Statut de la réponse API météo : ${reponse.statusCode}');
      print('📄 Corps de la réponse API météo : ${reponse.body}');

      if (reponse.statusCode == 200) {
        final donnees = jsonDecode(reponse.body);
        final meteo = DonneesMeteo(
          temperature: donnees['main']['temp'].toDouble(),
          nomVille: donnees['name'],
          pays: donnees['sys']['country'],
        );
        print('🌡️ Données météo obtenues pour ${meteo.nomVille} : ${meteo.temperature}°C');
        return meteo;
      } else {
        print('❌ Erreur API : ${reponse.statusCode} - ${reponse.body}');
        return null;
      }
    } catch (e) {
      print('💥 Erreur du service météo : $e');
      return null;
    }
  }

  static Future<DonneesMeteo?> testerAPI() async {
    try {
      print('🧪 Test de l\'API météo avec l\'URL Postman...');
      
      const url = 'https://api.openweathermap.org/data/2.5/weather?id=2246678&appid=638d81e58870c0d141c62ba76459c338&units=metric';
      print('🌐 URL de test : $url');
      
      final reponse = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'FlutterTodoApp/1.0',
        },
      ).timeout(const Duration(seconds: 10));

      print('📡 Statut de la réponse API test : ${reponse.statusCode}');
      print('📄 Corps de la réponse API test : ${reponse.body}');

      if (reponse.statusCode == 200) {
        final donnees = jsonDecode(reponse.body);
        final meteo = DonneesMeteo(
          temperature: donnees['main']['temp'].toDouble(),
          nomVille: donnees['name'],
          pays: donnees['sys']['country'],
        );
        print('🌡️ Données météo de test obtenues : ${meteo.nomVille}, ${meteo.temperature}°C');
        return meteo;
      } else {
        print('❌ Erreur API test : ${reponse.statusCode} - ${reponse.body}');
        return null;
      }
    } catch (e) {
      print('💥 Erreur du service météo de test : $e');
      return null;
    }
  }
}
