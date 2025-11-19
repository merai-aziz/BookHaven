import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  AppUser? _user;
  bool _isLoading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _auth.authStateChanges().listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        await _loadUserData(firebaseUser.uid);
      } else {
        _user = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      print("🔍 Chargement des données utilisateur pour: $uid");
      final doc = await _firestore.collection('users').doc(uid).get();
      
      if (doc.exists && doc.data() != null) {
        _user = AppUser.fromMap(doc.data()!);
        print("✅ Utilisateur chargé: ${_user?.displayName}");
      } else {
        print("⚠️ Aucune donnée utilisateur trouvée - CRÉATION AUTOMATIQUE");
        
        // CRÉER LE DOCUMENT UTILISATEUR AUTOMATIQUEMENT
        final currentUser = _auth.currentUser;
        final newUser = AppUser(
          uid: uid,
          email: currentUser?.email ?? '',
          displayName: currentUser?.displayName ?? 'Utilisateur',
          joinedDate: DateTime.now(),
        );
        
        try {
          await _firestore.collection('users').doc(uid).set(newUser.toMap());
          print("✅ Document utilisateur créé dans Firestore");
          _user = newUser;
        } catch (e) {
          print("❌ Erreur création Firestore: $e");
          _user = newUser; // Utiliser quand même l'utilisateur
        }
      }
    } catch (e) {
      print("❌ Erreur lors du chargement des données: $e");
      
      // Solution de secours
      final currentUser = _auth.currentUser;
      _user = AppUser(
        uid: uid,
        email: currentUser?.email ?? '',
        displayName: currentUser?.displayName ?? 'Utilisateur',
        joinedDate: DateTime.now(),
      );
      print("🔄 Utilisateur de secours créé");
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print("🔐 Tentative de connexion pour: $email");
      
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print("✅ Connexion Auth réussie: ${userCredential.user?.uid}");
      
      // FORCER le chargement des données utilisateur
      await _loadUserData(userCredential.user!.uid);
      
      _isLoading = false;
      notifyListeners();
      
      // VÉRIFIER que l'utilisateur est bien défini
      if (_user != null) {
        print("🎉 Redirection vers home - Utilisateur: ${_user!.displayName}");
        return true;
      } else {
        print("❌ Utilisateur toujours null après chargement");
        _error = "Erreur de chargement du profil";
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _getAuthErrorMessage(e);
      print("❌ Erreur de connexion: ${e.code} - ${e.message}");
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = "Une erreur inattendue s'est produite";
      print("❌ Erreur inattendue: $e");
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String displayName) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print("📝 Tentative d'inscription pour: $email");
      
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print("✅ Inscription Auth réussie: ${userCredential.user?.uid}");

      // Créer le document utilisateur dans Firestore
      final newUser = AppUser(
        uid: userCredential.user!.uid,
        email: email.trim(),
        displayName: displayName.trim(),
        joinedDate: DateTime.now(),
      );

      try {
        await _firestore.collection('users').doc(newUser.uid).set(newUser.toMap());
        print("✅ Document utilisateur créé dans Firestore");
      } catch (e) {
        print("❌ Erreur lors de la création dans Firestore: $e");
        // Continuer même si Firestore échoue
      }
      
      _user = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _getAuthErrorMessage(e);
      print("❌ Erreur d'inscription: ${e.code} - ${e.message}");
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = "Une erreur inattendue s'est produite";
      print("❌ Erreur inattendue: $e");
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      _user = null;
      notifyListeners();
    } catch (e) {
      _error = "Erreur lors de la déconnexion";
      notifyListeners();
    }
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Un compte existe déjà avec cet email';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'invalid-email':
        return 'Email invalide';
      case 'network-request-failed':
        return 'Erreur de réseau. Vérifiez votre connexion';
      default:
        return 'Une erreur est survenue: ${e.message}';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}