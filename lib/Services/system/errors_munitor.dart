
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

const String _baseUrl = 'https://sua-api.exemplo.com/v1';

enum ApiFailureType {
  noInternet,
  communicationFailure,
  internalServerError,
  clientError,
  unknown,
}

class ApiError implements Exception {
  final ApiFailureType type;
  final String message;
  final int? statusCode;

  ApiError({
    required this.type,
    required this.message,
    this.statusCode,
  });

  @override
  String toString() {
    return 'ApiError(Tipo: $type, Status: $statusCode, Mensagem: $message)';
  }
}

/// Modelo para o resultado da verificação do munícipe (NIC/NUIT).
class CitizenCheckResult {
  /// Indica se o munícipe foi encontrado na base de dados.
  final bool found;
  /// Se encontrado, esta é a ID do registo existente.
  final String? citizenId;
  /// Mensagem de retorno da API.
  final String message;

  CitizenCheckResult({
    required this.found,
    this.citizenId,
    required this.message,
  });

  factory CitizenCheckResult.fromJson(Map<String, dynamic> json) {
    // Assumimos que a API retorna 'true' ou 'false' no campo 'found'
    return CitizenCheckResult(
      found: json['found'] as bool,
      citizenId: json['citizenId'] as String?,
      message: json['message'] as String,
    );
  }
}

