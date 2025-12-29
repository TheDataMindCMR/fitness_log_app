import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sql.dart';
import '../services/database_helper.dart';
final authProvider = StateNotifierProvider<AuthProvider,User?>((ref) {
  return AuthProvider();
});

class AuthProvider extends StateNotifier<User?> {
  final FirebaseAuth _auth = FirebaseAuth.instance;



  AuthProvider() :super(FirebaseAuth.instance.currentUser) {
    _auth.authStateChanges().listen((user) {
      state = user;
    });
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return "Email incorrect";
      if (e.code == 'wrong-password') return "Mot de passe incorrect";
      return "Email ou Mot de passe incorrect";
    }
  }

  Future<String?> signUp(String email, String password, String goal) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Enregistrer l'objectif de l'utilisateur dans la base de données
      state=_auth.currentUser;
      final db = await SQLiteService().database;
      await db.insert('user_goals', {
        'userId': _auth.currentUser!.uid,
        'target': double.parse(goal),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') return "Email déjà utilisé";
      if (e.code == 'weak-password') return "Mot de passe trop faible";
      return "Erreur d'inscription";
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
