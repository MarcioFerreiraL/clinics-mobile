# Distribuição do app

O app é distribuído como **APK Android assinado**, publicado pelo CI na release fixa [`app-latest`](https://github.com/MarcioFerreiraL/clinics-mobile/releases/tag/app-latest). Não há site de download nem versão web publicada.

## Android: chave de assinatura

A chave fica **fora do Git** (`~/Keystores-clinics/`, com `LEIA-ME.txt`). **Faça backup:** sem ela não é possível atualizar o app já instalado nos aparelhos.

Para o CI assinar o APK, crie estes secrets no repositório do app (Settings → Secrets and variables → Actions):

| Secret | Valor |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | conteúdo de `clinics-release.jks.base64` |
| `ANDROID_KEYSTORE_PASSWORD` | senha do keystore |
| `ANDROID_KEY_ALIAS` | `clinics` |
| `ANDROID_KEY_PASSWORD` | senha da chave |

Sem eles o job de release só emite um aviso. Build local assinado: coloque as credenciais em `android/key.properties` (ignorado pelo Git) e rode `flutter build apk --release --dart-define-from-file=.env`.
