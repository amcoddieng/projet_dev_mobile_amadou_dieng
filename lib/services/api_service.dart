import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/todo.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.98/todo';
  // AJOUTÉ : Méthode pour tester la connectivité
  static Future<bool> testConnection() async {
    try {
      print('🔍 Test de connexion vers : $baseUrl');
      
      final response = await http.get(
        Uri.parse('$baseUrl/test_connection.php'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      print('📡 Code réponse test connexion : ${response.statusCode}');
      print('📄 Corps réponse test connexion : ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          return data['success'] == true; // Retourne vrai si succès
        } catch (e) {
          // Si ce n'est pas du JSON mais que le statut est 200, considérer comme OK
          return true;
        }
      }
      return false; // Code HTTP autre que 200
    } catch (e) {
      print('❌ Erreur test connexion : $e');
      return false; // Exception levée
    }
  }
  
  // Inscription d'un utilisateur
  static Future<User?> register(String email, String password) async {
    try {
      print('Tentative d\'inscription : $email');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 30)); // Timeout ajouté

      print('Statut réponse inscription : ${response.statusCode}');
      print('Corps réponse inscription : ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.trim().isEmpty) {
          print('Corps de réponse vide');
          return null;
        }
        
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['user'] != null) {
          try {
            return User.fromJson(data['user']); // Convertit JSON en objet User
          } catch (parseError) {
            print('Erreur parsing données utilisateur : $parseError');
            print('Données utilisateur reçues : ${data['user']}');
            return null;
          }
        } else {
          print('Échec inscription : ${data['message']}');
        }
      }
      return null;
    } catch (e) {
      print('Erreur inscription : $e');
      return null;
    }
  }

  // Connexion d'un utilisateur
  static Future<User?> login(String email, String password) async {
    try {
      print('Tentative de connexion : $email');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Statut réponse connexion : ${response.statusCode}');
      print('Corps réponse connexion : "${response.body}"');
      print('Longueur corps réponse : ${response.body.length}');

      if (response.statusCode == 200) {
        if (response.body.trim().isEmpty) {
          print('Corps de réponse vide depuis l\'API login');
          return null;
        }
        
        try {
          final data = jsonDecode(response.body);
          if (data['success'] == true && data['user'] != null) {
            try {
              return User.fromJson(data['user']); // Conversion JSON -> User
            } catch (parseError) {
              print('Erreur parsing données utilisateur : $parseError');
              print('Données utilisateur reçues : ${data['user']}');
              return null;
            }
          } else {
            print('Échec connexion : ${data['message']}');
          }
        } catch (jsonError) {
          print('Erreur décodage JSON : $jsonError');
          print('Réponse brute : "${response.body}"');
          return null;
        }
      } else {
        print('Erreur HTTP : ${response.statusCode}');
      }
      return null;
    } catch (e) {
      print('Erreur connexion : $e');
      return null;
    }
  }

  // Récupérer les todos d'un utilisateur
  static Future<List<Todo>> getTodos(int accountId) async {
    try {
      print('Récupération des todos pour le compte : $accountId');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/todos.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': accountId}),
      ).timeout(const Duration(seconds: 10));

      print('Réponse getTodos : ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['todos'] != null) {
          List<Todo> todos = [];
          try {
            for (var todoData in data['todos']) {
              todos.add(Todo.fromJson(todoData)); // Ajoute chaque todo à la liste
            }
            return todos;
          } catch (parseError) {
            print('Erreur parsing todos : $parseError');
            return [];
          }
        }
      }
      return [];
    } catch (e) {
      print('Erreur getTodos : $e');
      return [];
    }
  }

  // Créer un nouveau todo
  static Future<bool> createTodo(Todo todo) async {
    try {
      print('Création du todo : ${todo.todo}');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/inserttodo.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(todo.toApiJson()),
      ).timeout(const Duration(seconds: 10));

      print('Réponse création todo : ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Erreur création todo : $e');
      return false;
    }
  }

  // Mettre à jour un todo existant
  static Future<bool> updateTodo(Todo todo) async {
    try {
      print('Mise à jour du todo : ${todo.id}');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/updatetodo.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': todo.id,
          'date': todo.date.toIso8601String().split('T')[0], // Format YYYY-MM-DD
          'todo': todo.todo,
          'done': todo.done,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Réponse mise à jour todo : ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Erreur mise à jour todo : $e');
      return false;
    }
  }

  // Supprimer un todo
  static Future<bool> deleteTodo(int todoId) async {
    try {
      print('Suppression du todo : $todoId');
      print('URL utilisée : $baseUrl');
      
      final response = await http.post(
        Uri.parse('$baseUrl/deletetodo.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': todoId}),
      ).timeout(const Duration(seconds: 10));

      print('Réponse suppression todo : ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Erreur suppression todo : $e');
      return false;
    }
  }
}
