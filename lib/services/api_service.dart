// lib/services/api_service.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/endereco_model.dart';
import '../models/pokemon_model.dart';

/// Resultado genérico para encapsular sucesso ou erro de uma requisição.
class ApiResult<T> {
  final T? data;
  final String? errorMessage;
  final ApiErrorType? errorType;

  ApiResult.success(this.data)
      : errorMessage = null,
        errorType = null;

  ApiResult.failure(this.errorMessage, this.errorType)
      : data = null;

  bool get isSuccess => data != null;
}

enum ApiErrorType {
  timeout,
  noConnection,
  serverError,
  notFound,
  unknown,
}

class ApiService {
  static const Duration _timeout = Duration(seconds: 10);

  // ─── ViaCEP ───────────────────────────────────────────────────────────────

  Future<ApiResult<EnderecoModel>> buscarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'\D'), '');

    if (cepLimpo.length != 8) {
      return ApiResult.failure(
        'CEP inválido. Digite exatamente 8 dígitos numéricos.',
        ApiErrorType.unknown,
      );
    }

    try {
      final uri = Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/');
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        return ApiResult.failure(
          'Erro no servidor ViaCEP (código ${response.statusCode}). '
          'Tente novamente mais tarde.',
          ApiErrorType.serverError,
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final endereco = EnderecoModel.fromJson(json);

      if (endereco.erro) {
        return ApiResult.failure(
          'CEP não encontrado. Verifique o número e tente novamente.',
          ApiErrorType.notFound,
        );
      }

      return ApiResult.success(endereco);
    } on TimeoutException {
      return ApiResult.failure(
        'A requisição demorou mais de 10 segundos. '
        'Verifique sua conexão e tente novamente.',
        ApiErrorType.timeout,
      );
    } on SocketException {
      return ApiResult.failure(
        'Sem conexão com a internet. '
        'Verifique sua rede e tente novamente.',
        ApiErrorType.noConnection,
      );
    } catch (e) {
      return ApiResult.failure(
        'Erro inesperado: ${e.toString()}',
        ApiErrorType.unknown,
      );
    }
  }

  // ─── PokéAPI ─────────────────────────────────────────────────────────────

  Future<ApiResult<PokemonModel>> buscarPokemon(String nomeOuId) async {
    final query = nomeOuId.trim().toLowerCase();

    if (query.isEmpty) {
      return ApiResult.failure(
        'Digite o nome ou número de um Pokémon.',
        ApiErrorType.unknown,
      );
    }

    try {
      final uri = Uri.parse('https://pokeapi.co/api/v2/pokemon/$query');
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode == 404) {
        return ApiResult.failure(
          'Pokémon "$nomeOuId" não encontrado. '
          'Tente outro nome ou número.',
          ApiErrorType.notFound,
        );
      }

      if (response.statusCode != 200) {
        return ApiResult.failure(
          'Erro no servidor PokéAPI (código ${response.statusCode}). '
          'Tente novamente mais tarde.',
          ApiErrorType.serverError,
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final pokemon = PokemonModel.fromJson(json);

      return ApiResult.success(pokemon);
    } on TimeoutException {
      return ApiResult.failure(
        'A requisição demorou mais de 10 segundos. '
        'Verifique sua conexão e tente novamente.',
        ApiErrorType.timeout,
      );
    } on SocketException {
      return ApiResult.failure(
        'Sem conexão com a internet. '
        'Verifique sua rede e tente novamente.',
        ApiErrorType.noConnection,
      );
    } catch (e) {
      return ApiResult.failure(
        'Erro inesperado: ${e.toString()}',
        ApiErrorType.unknown,
      );
    }
  }
}