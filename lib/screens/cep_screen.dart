// lib/screens/cep_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/endereco_model.dart';
import '../services/api_service.dart';
import '../widgets/error_card.dart';

class CepScreen extends StatefulWidget {
  const CepScreen({super.key});

  @override
  State<CepScreen> createState() => _CepScreenState();
}

class _CepScreenState extends State<CepScreen> {
  final _apiService = ApiService();
  final _cepController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _logradouroController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _ufController = TextEditingController();
  final _complementoController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  ApiErrorType? _errorType;
  EnderecoModel? _endereco;

  @override
  void dispose() {
    _cepController.dispose();
    _logradouroController.dispose();
    _bairroController.dispose();
    _cidadeController.dispose();
    _ufController.dispose();
    _complementoController.dispose();
    super.dispose();
  }

  void _limparResultado() {
    _logradouroController.clear();
    _bairroController.clear();
    _cidadeController.clear();
    _ufController.clear();
    _complementoController.clear();
    _endereco = null;
    _errorMessage = null;
    _errorType = null;
  }

  Future<void> _buscarCep() async {
    setState(() {
      _isLoading = true;
      _limparResultado();
    });

    final result = await _apiService.buscarCep(_cepController.text);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _endereco = result.data;
        _logradouroController.text = result.data!.logradouro;
        _bairroController.text = result.data!.bairro;
        _cidadeController.text = result.data!.localidade;
        _ufController.text = result.data!.uf;
        _complementoController.text = result.data!.complemento;
      } else {
        _errorMessage = result.errorMessage;
        _errorType = result.errorType;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabeçalho
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Consulta de CEP',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Powered by ViaCEP',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Campo CEP
              Text(
                'Digite o CEP',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cepController,
                      keyboardType: TextInputType.number,
                      maxLength: 9,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _CepInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        hintText: '00000-000',
                        counterText: '',
                        prefixIcon: const Icon(Icons.pin_drop_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      onFieldSubmitted: (_) => _buscarCep(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _buscarCep,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.search),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Erro
              if (_errorMessage != null)
                ErrorCard(
                  message: _errorMessage!,
                  errorType: _errorType,
                  onRetry: _buscarCep,
                ),

              // Resultado
              if (_endereco != null) ...[
                const Divider(height: 32),
                Text(
                  'Endereço encontrado',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CEP: ${_endereco!.cep}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                _buildReadOnlyField('Logradouro', _logradouroController,
                    Icons.route_outlined),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildReadOnlyField(
                          'Bairro', _bairroController, Icons.holiday_village_outlined),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: _buildReadOnlyField('UF', _ufController, Icons.flag_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildReadOnlyField(
                    'Cidade', _cidadeController, Icons.location_city_outlined),
                if (_complementoController.text.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildReadOnlyField(
                      'Complemento', _complementoController, Icons.info_outlined),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(
      String label, TextEditingController ctrl, IconData icon) {
    return TextFormField(
      controller: ctrl,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
      ),
    );
  }
}

// Formata automaticamente como 00000-000
class _CepInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length && i < 8; i++) {
      if (i == 5) buffer.write('-');
      buffer.write(digits[i]);
    }

    final formatted = buffer.toString();
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}