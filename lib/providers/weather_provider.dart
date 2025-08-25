import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/weather_service.dart';

class MeteoProvider with ChangeNotifier {
  DonneesMeteo? _donneesMeteo;
  Position? _position;
  bool _estChargement = false;
  String? _erreur;
  String _sourceMeteo = '';

  DonneesMeteo? get donneesMeteo => _donneesMeteo;
  double? get temperature => _donneesMeteo?.temperature;
  String? get nomVille => _donneesMeteo?.nomVille;
  String? get pays => _donneesMeteo?.pays;
  Position? get position => _position;
  bool get estChargement => _estChargement;
  String? get erreur => _erreur;
  String get sourceMeteo => _sourceMeteo;

  Future<void> chargerMeteo() async {
    _estChargement = true;
    _erreur = null;
    _sourceMeteo = '';
    notifyListeners();

    try {
      print('🚀 Début du chargement des données météo...');
      
      // Tester d'abord l'API avec l'URL de test
      print('🧪 Test de l’API météo...');
      final meteoTest = await ServiceMeteo.testerAPI();
      if (meteoTest != null) {
        _donneesMeteo = meteoTest;
        _sourceMeteo = 'API test (ID: 2246678)';
        _estChargement = false;
        notifyListeners();
        return;
      }

      // Vérifier si les services de localisation sont activés
      bool serviceActif = await Geolocator.isLocationServiceEnabled();
      print('📍 Services de localisation actifs : $serviceActif');
      if (!serviceActif) {
        print('⚠️ Services désactivés, utilisation de la ville par défaut');
        await _chargerMeteoParVille();
        return;
      }

      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      print('📍 Permission actuelle : $permission');
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        print('📍 Permission après demande : $permission');
        if (permission == LocationPermission.denied) {
          print('⚠️ Permissions refusées, utilisation de la ville par défaut');
          await _chargerMeteoParVille();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('⚠️ Permissions refusées définitivement, utilisation de la ville par défaut');
        await _chargerMeteoParVille();
        return;
      }

      // Obtenir la position actuelle
      print('📍 Obtention de la position...');
      try {
        _position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 15),
        );

        print('✅ Position obtenue : ${_position!.latitude}, ${_position!.longitude}');

        _donneesMeteo = await ServiceMeteo.obtenirDonneesMeteo(
          _position!.latitude,
          _position!.longitude,
        );

        if (_donneesMeteo != null) {
          _sourceMeteo = 'GPS (${_position!.latitude.toStringAsFixed(2)}, ${_position!.longitude.toStringAsFixed(2)})';
          print('✅ Données météo obtenues via GPS : ${_donneesMeteo!.nomVille}, ${_donneesMeteo!.temperature}°C');
        } else {
          print('⚠️ Échec des données GPS, utilisation de la ville par défaut');
          await _chargerMeteoParVille();
        }
      } catch (e) {
        print('❌ Erreur position : $e');
        print('⚠️ Utilisation de la ville par défaut suite à une erreur GPS');
        await _chargerMeteoParVille();
      }

    } catch (e) {
      print('💥 Erreur générale : $e');
      _erreur = 'Erreur lors du chargement de la météo : $e';
      await _chargerMeteoParVille();
    } finally {
      _estChargement = false;
      notifyListeners();
    }
  }

  Future<void> _chargerMeteoParVille() async {
    try {
      print('🏙️ Chargement météo par ville (fallback)...');
      _donneesMeteo = await ServiceMeteo.obtenirDonneesMeteoParVille(ville: 'Paris');

      if (_donneesMeteo != null) {
        _sourceMeteo = 'Paris (fallback)';
        print('✅ Données météo fallback obtenues : ${_donneesMeteo!.nomVille}, ${_donneesMeteo!.temperature}°C');
        _erreur = null;
      } else {
        _erreur = 'Impossible de récupérer la température';
      }
    } catch (e) {
      print('💥 Erreur fallback météo : $e');
      _erreur = 'Erreur lors du chargement de la météo : $e';
    }
  }

  // Forcer le rechargement
  Future<void> rafraichirMeteo() async {
    await chargerMeteo();
  }
}
