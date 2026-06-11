# AppFlutter — Aula 15: HTTP e Consumo de APIs REST

Aplicativo Flutter desenvolvido para a Atividade Prática da Aula 15, consumindo duas APIs públicas reais com tratamento completo de erros de rede.

---

## APIs utilizadas

| API | Endpoint | Finalidade |
|-----|----------|------------|
| [ViaCEP](https://viacep.com.br) | `https://viacep.com.br/ws/{cep}/json/` | Busca de endereço por CEP |
| [PokéAPI](https://pokeapi.co) | `https://pokeapi.co/api/v2/pokemon/{nome}` | Dados de Pokémon por nome ou número |

---

## Funcionalidades

### Aba 1 — Busca de CEP
- Campo com máscara automática `00000-000`
- Preenchimento automático dos campos de endereço ao confirmar o CEP
- Validação local: exige exatamente 8 dígitos antes de fazer a requisição
- Mensagem de erro quando o CEP não existe (`"erro": true` na resposta)

### Aba 2 — PokéDex
- Busca por nome (`pikachu`) ou número (`25`)
- Exibe sprite, tipos com cores, altura, peso, habilidades e stats base
- Chips de acesso rápido para Pokémon populares

---

## Estrutura do projeto

```
lib/
├── main.dart                   # Ponto de entrada + navegação
├── models/
│   ├── endereco_model.dart     # Modelo ViaCEP com fromJson
│   └── pokemon_model.dart      # Modelo PokéAPI com fromJson
├── services/
│   └── api_service.dart        # Requisições HTTP + tratamento de erros
├── screens/
│   ├── cep_screen.dart         # Tela de busca de CEP
│   └── pokemon_screen.dart     # Tela da PokéDex
└── widgets/
    └── error_card.dart         # Widget reutilizável de erro
```

---

## Erros tratados

| Exceção | Causa |
|---------|-------|
| `TimeoutException` | Requisição sem resposta em mais de 10 segundos |
| `SocketException` | Dispositivo sem conexão com a internet |
| Status HTTP ≠ 200 | Servidor retornou erro (404, 500, etc.) |
| `"erro": true` (ViaCEP) | CEP válido em formato mas inexistente no cadastro |

Todos os erros exibem um `ErrorCard` com ícone contextual e botão de "Tentar novamente". Durante as requisições é exibido `CircularProgressIndicator`.

---

## Como executar

**Pré-requisitos:** Flutter SDK instalado e um dispositivo/emulador Android conectado.

```bash
# Instalar dependências
flutter pub get

# Executar o app
flutter run
```

**Dependências** (`pubspec.yaml`):
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
```

---

## Permissão de internet

Adicionada no `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

---

## Como testar o tratamento de erros

| Cenário | Como simular |
|---------|-------------|
| `SocketException` | Ativar modo avião no dispositivo |
| `TimeoutException` | Usar rede muito lenta ou throttling nas DevTools |
| Status 404 | Buscar CEP `00000000` ou Pokémon `aaaaaaaa` |
| CEP inválido | Digitar menos de 8 dígitos |