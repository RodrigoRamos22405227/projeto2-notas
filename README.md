# App de Notas Pessoais (Projeto Intermédio)

## Sobre o Projeto
Esta é uma aplicação mobile feita em Flutter para o projeto de avaliação. Basicamente, é uma app de notas onde podemos criar, editar, ler e apagar notas (CRUD completo). A app está ligada ao Firebase Firestore, por isso as notas ficam todas guardadas na cloud e atualizam em tempo real em qualquer dispositivo.

## Bónus: Integração da API Externa
**Qual API usei?** [Quotable API](https://api.quotable.io/random)
**Porquê?** Achei que numa app de notas pessoais ou de diário, faz sentido ter um pouco de inspiração. Por isso, usei esta API para mostrar uma citação aleatória sempre que o utilizador abre os detalhes de uma nota.
**Como foi implementado:**
- Usei o pacote `http` para fazer o pedido GET à API.
- Coloquei tudo dentro de um bloco `try-catch`. Assim, se a internet falhar ou a API estiver em baixo, a app não "estoira" e mostra apenas uma frase motivacional por defeito.
- A citação é carregada no ecrã usando um `FutureBuilder`.

## Arquitetura (Os 3 Ecrãs)
1. **Ecrã Principal (ListScreen):** Mostra todas as notas num `ListView`. Usei um `StreamBuilder` a ler do Firestore para que, se eu adicionar uma nota na base de dados, ela apareça logo aqui sem ter de atualizar a página.
2. **Criar/Editar (AddEditScreen):** Aproveitei o mesmo formulário tanto para criar novas notas como para editar as antigas. Tem validações nos campos de texto para não deixar gravar notas com títulos ou conteúdos vazios.
3. **Detalhes (DetailScreen):** É o ecrã de leitura. Mostra a nota completa, tem a citação da API no fundo e um ícone para apagar a nota (que abre primeiro um `AlertDialog` para confirmar, para evitar apagar sem querer).

## Gestão de Estado e Erros
- **Provider:** Usei a classe `NoteProvider` para tratar de toda a comunicação com o Firebase (para separar a lógica da interface). É este provider que apanha os erros do Firebase (`FirebaseException`) e manda mensagens amigáveis para os utilizadores através de *SnackBars*.
- **setState:** Usei o estado local apenas para coisas simples da interface, como trocar a categoria selecionada na caixa do Dropdown.

# As Minhas Notas — Projeto 2

Aplicação móvel de gestão de notas pessoais desenvolvida em Flutter, com autenticação de utilizadores, base de dados isolada na cloud (Cloud Firestore), funcionalidades nativas do dispositivo e integração com API REST externa.

**Autor:** Rodrigo Garcia Ramos 
**Número de Aluno:** a22405227
**Disciplina:** Sistemas Móveis Empresariais


---

## Funcionalidades Implementadas

* **Autenticação (Firebase Auth):**
    * Registo e Login com Email e Password (com validação de formulários).
    * Recuperação de password por email.
    * Login com conta Google (`google_sign_in`).
    * Gestão de sessão automática via `StreamBuilder` e ecrã de Perfil com *Sign Out*.
* **Base de Dados Cloud Isolada (Cloud Firestore):**
    * CRUD completo de notas (Criar, Ler, Editar, Apagar) em tempo real.
    * Isolamento de dados por utilizador na estrutura `users/{uid}/notes`.
    * Regras de segurança (`firestore.rules`) que impedem o acesso a dados de outros utilizadores.
* **Gestão de Estado & Preferências:**
    * Arquitetura limpa com 3 Providers (`AuthProvider`, `NoteProvider`, `SettingsProvider`).
    * Modo Escuro (*Dark Mode*) persistido localmente com `SharedPreferences`.
* **Funcionalidades Nativas do Dispositivo:**
    * **Câmara e Galeria (`image_picker`):** Anexar fotografias às notas (com compressão e armazenamento em Base64 no Firestore).
    * **Partilha Nativa (`share_plus`):** Partilhar o conteúdo das notas diretamente para outras aplicações do sistema.
* **Integração com API REST + Cache Local:**
    * Consumo da API pública **DummyJSON Quotes** (3 endpoints: citação aleatória, listagem de citações e consulta por ID).
    * Cartão de *Inspiração do Dia* com cache local (`SharedPreferences`) para suporte offline.
    * Ecrã *Explorar Citações* com pesquisa e opção de guardar qualquer citação como nota.
---

## Demonstração

* **Vídeo de Demonstração:** [Ver vídeo aqui](https://youtu.be/xg_v5wIE2X8)

---

## Estrutura do Projeto

```text
lib/
├── models/
│   └── note.dart
├── providers/
│   ├── auth_provider.dart
│   ├── note_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   ├── add_edit_screen.dart
│   ├── detail_screen.dart
│   ├── list_screen.dart
│   └── quotes_screen.dart
├── services/
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── utils/
│   └── validators.dart
└── main.dart
