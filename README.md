# Clinics

Aplicativo móvel que compara preços de exames e consultas em clínicas de **Surubim-PE** e leva o paciente ao WhatsApp da clínica com a mensagem pronta.

Projeto da disciplina **Programação para Dispositivos Móveis**.

## Integrantes

- Márcio Ferreira Lima
- Lucas Nascimento Barros

## O problema

Em cidades pequenas, saber quanto cada clínica cobra por um exame exige ligar ou ir de uma em uma. O Clinics reúne os preços em um só lugar. O app não agenda nem cobra: ele aproxima o paciente da clínica.

## Links

| O quê | Onde |
|---|---|
| APK assinado (Android) | [Release app-latest](https://github.com/MarcioFerreiraL/clinics-mobile/releases/tag/app-latest) |
| Documentação da API (Swagger) | https://clinics.marciodev.com/swagger-ui/index.html |
| Back-end | [clinics-backend](https://github.com/MarcioFerreiraL/clinics-backend) |
| Protótipo | [Google Stitch](https://stitch.withgoogle.com/preview/7892859562446275708?node-id=7bfe8cef52094b30b5569ae58ea2e7c9) |

## Funcionalidades

**Visitante**
- Buscar exames pelo nome ou por categoria (Sangue, Raio-X, Consultas, Cardio e Ultrassom)
- Filtrar por bairro, preço e nota, e ordenar os resultados
- Buscar clínicas pelo nome
- Ver preparo, formas de pagamento, histórico de preço e a ficha da clínica
- Chamar a clínica no WhatsApp

**Paciente**
- Cadastro com aceite dos termos (LGPD), login e recuperação de senha
- Favoritar exames e avaliar clínicas
- Editar perfil, foto e senha
- Exportar os próprios dados e excluir a conta

**Equipe da clínica e administrador (RBAC)**
- Minha clínica: ver e editar os dados da clínica
- Meus exames: cadastrar e editar ofertas e preços
- Minhas permissões: o que o cargo da conta pode fazer
- Painel Admin: visão geral, contas, permissões e cadastro de clínica com gestor

## Recursos do dispositivo

| Recurso | Uso no app | Pacote |
|---|---|---|
| Câmera e galeria | Foto de perfil | `image_picker` |
| Microfone | Busca por voz | `speech_to_text` |
| Notificações locais | Lembrete de preparo do exame (Android) | `flutter_local_notifications` |
| Biometria | Entrar com digital ou senha do aparelho | `local_auth` |

## Protótipo das telas

| Login e cadastro | Início e busca | Menu lateral |
| :---: | :---: | :---: |
| <img src="docs/prototype/pages/1._login_cadastro_onboarding/screen.png" width="240" alt="Login e cadastro" /> | <img src="docs/prototype/pages/2._in_cio_busca_centralizada/screen.png" width="240" alt="Início e busca" /> | <img src="docs/prototype/pages/3._menu_lateral_drawer/screen.png" width="240" alt="Menu lateral" /> |

| Resultados | Detalhes do exame | Ficha da clínica |
| :---: | :---: | :---: |
| <img src="docs/prototype/pages/4._resultados_de_busca_compara_o/screen.png" width="240" alt="Resultados" /> | <img src="docs/prototype/pages/5._detalhes_do_exame/screen.png" width="240" alt="Detalhes do exame" /> | <img src="docs/prototype/pages/9._perfil_p_blico_da_cl_nica/screen.png" width="240" alt="Ficha da clínica" /> |

| Perfil | Painel da clínica | Gestão de exames |
| :---: | :---: | :---: |
| <img src="docs/prototype/pages/6._perfil_do_usu_rio/screen.png" width="240" alt="Perfil" /> | <img src="docs/prototype/pages/7._painel_da_cl_nica_dashboard/screen.png" width="240" alt="Painel da clínica" /> | <img src="docs/prototype/pages/8._gest_o_de_exames_da_cl_nica/screen.png" width="240" alt="Gestão de exames" /> |

## Casos de uso

```mermaid
flowchart LR
    V(["👤 Visitante"])
    P(["🧑 Paciente"])
    G(["🏥 Gestor / Atendente / Admin"])

    subgraph SIS["Sistema Clinics"]
        direction TB
        UC01(["UC01 Cadastrar conta (com aceite LGPD)"])
        UC02(["UC02 Autenticar"])
        UC03(["UC03 Buscar e comparar exames"])
        UC04(["UC04 Ver detalhes do exame"])
        UC05(["UC05 Ver perfil da clínica"])
        UC07(["UC07 Contatar clínica por WhatsApp"])
        UC08(["UC08 Ver histórico de preço"])
        UC09(["UC09 Favoritar exames"])
        UC10(["UC10 Avaliar clínica"])
        UC11(["UC11 Gerenciar perfil"])
        UC12(["UC12 Alterar senha"])
        UC14(["UC14 Recuperar senha"])
        UC15(["UC15 Exportar meus dados"])
        UC16(["UC16 Excluir conta"])
        UC17(["UC17 Gerir clínica e ofertas"])
        UC18(["UC18 Gerir contas e permissões (RBAC)"])
    end

    V --> UC01
    V --> UC02
    V --> UC03
    V --> UC04
    V --> UC05
    V --> UC07
    V --> UC08
    V --> UC14
    P --> UC09
    P --> UC10
    P --> UC11
    P --> UC12
    P --> UC15
    P --> UC16
    P -. "é um" .-> V
    G --> UC17
    G --> UC18

    UC09 -. "«include»" .-> UC02
    UC10 -. "«include»" .-> UC02
    UC11 -. "«include»" .-> UC02
    UC12 -. "«include»" .-> UC02
    UC15 -. "«include»" .-> UC02
    UC16 -. "«include»" .-> UC02
    UC17 -. "«include»" .-> UC02
    UC18 -. "«include»" .-> UC02
    UC04 -. "«extend»" .-> UC03
    UC07 -. "«extend»" .-> UC04
    UC08 -. "«extend»" .-> UC04
    UC05 -. "«extend»" .-> UC04
```

A especificação, o estado de cada caso de uso e os testes estão em [04 · Casos de uso](https://github.com/MarcioFerreiraL/clinics-backend/blob/develop/docs/04-casos-de-uso.md). O diagrama de classes está em [06 · Arquitetura](https://github.com/MarcioFerreiraL/clinics-backend/blob/develop/docs/06-arquitetura-e-classes.md) e o modelo de dados em [05 · Modelo de dados](https://github.com/MarcioFerreiraL/clinics-backend/blob/develop/docs/05-modelo-de-dados.md).

## Tecnologias

| Camada | Tecnologias |
|---|---|
| App | Flutter, Dart, Riverpod, GoRouter, Dio, `flutter_secure_storage` (token) |
| Back-end | Java 25, Spring Boot, Spring Security, JWT, BCrypt |
| Banco | PostgreSQL com migrações Flyway |
| Entrega | GitHub Actions, Docker, Cloudflare Tunnel |

## Arquitetura

```mermaid
flowchart LR
    A[App Flutter] -->|HTTPS + JWT| B[API REST Spring Boot]
    B --> C[(PostgreSQL)]
    A -->|link| W[WhatsApp da clínica]
```

O código do app é organizado por funcionalidade:

```
clinics/lib/
├── core/       # rede, rotas, tema, armazenamento e recursos do dispositivo
└── features/   # auth, search, exam, clinic, favorites, profile, settings,
                # access, admin, myclinic, myexams, splash
```

## Como executar

Pré-requisito: Flutter instalado.

```bash
cd clinics
cp .env.example .env    # ajuste API_BASE_URL se usar a API local
flutter pub get
flutter run --dart-define-from-file=.env
```

Testes e análise:

```bash
flutter analyze
flutter test
```

Para rodar a API na sua máquina, siga o README do [back-end](https://github.com/MarcioFerreiraL/clinics-backend). A assinatura e a publicação do APK estão em [`docs/DISTRIBUICAO.md`](docs/DISTRIBUICAO.md).
