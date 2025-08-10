// contact_model.dart
import 'package:flutter/material.dart';

class ContactMessage {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String sujet;
  final String message;
  final int? userId;
  final DateTime? createdAt;
  final String? statut;  // Changé de ContactStatus à String

  ContactMessage({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    required this.sujet,
    required this.message,
    this.userId,
    this.createdAt,
    this.statut,  // Maintenant un String nullable
  });

  factory ContactMessage.fromJson(Map<String, dynamic> json) {
    return ContactMessage(
      id: json['id'] as int?,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'],
      sujet: json['sujet'] ?? '',
      message: json['message'] ?? '',
      userId: json['user_id'] as int?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      statut: json['statut'],  // Directement utilisé comme String
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'sujet': sujet,
      'message': message,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
      'statut': statut,
    };
  }

  String get fullName => '$prenom $nom'.trim();

  String get formattedDate => createdAt != null
      ? '${createdAt!.day}/${createdAt!.month}/${createdAt!.year} ${createdAt!.hour}:${createdAt!.minute.toString().padLeft(2, '0')}'
      : '';

  ContactMessage copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    String? telephone,
    String? sujet,
    String? message,
    int? userId,
    DateTime? createdAt,
    String? statut,
  }) {
    return ContactMessage(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      sujet: sujet ?? this.sujet,
      message: message ?? this.message,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      statut: statut ?? this.statut,
    );
  }
}