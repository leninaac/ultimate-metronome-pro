# CI/CD — Guia de Configuração

## Workflows

| Arquivo | Quando roda | O que faz |
|---------|------------|-----------|
| `ci.yml` | Todo push e PR | analyze + testes |
| `cd-android.yml` | Push no main | build AAB assinado + upload Play Store |

---

## Como cadastrar os secrets no GitHub

1. Acesse seu repositório no GitHub
2. **Settings → Secrets and variables → Actions → New repository secret**

---

## Secrets necessários

### CI (`ci.yml`)
Nenhum secret necessário — só roda testes.

### CD Android (`cd-android.yml`)

#### `KEYSTORE_BASE64`
```bash
# No terminal, na raiz do projeto:
base64 -i android/upload-keystore.jks | pbcopy
# Cole o resultado como valor do secret
```

#### `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`
Esses valores estão no seu `android/key.properties` local (não commitado).

#### `GOOGLE_PLAY_JSON_KEY`
1. Acesse [Play Console](https://play.google.com/console)
2. **Setup → API access → Link to a Google Cloud project**
3. Crie uma service account com permissão **Release manager**
4. Baixe o JSON da service account
5. Cole o conteúdo inteiro do JSON como valor do secret

---

## Fluxo de trabalho recomendado

```
feature/minha-feature
    ↓ push
    CI roda (testes + analyze)
    ↓ PR para main
    CI roda novamente no PR
    ↓ merge aprovado
    CD Android roda automaticamente
    ↓
    App disponível na faixa interna do Play Store
    ↓ (manual no Play Console)
    Promover para alfa → beta → produção
```

---

## Versão do app

O versionamento é controlado pelo `pubspec.yaml`:
```yaml
version: 1.0.0+1
#        ^   ^
#        |   buildNumber (versionCode no Android)
#        versionName
```

Incremente o `+N` a cada release. O Play Store rejeita uploads com
`versionCode` igual ou menor ao já publicado.
