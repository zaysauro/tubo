# Tubo

App nativo para macOS pra assistir **só os vídeos dos canais que você segue** no YouTube,
logado na sua conta, sem Shorts, sem recomendações, sem "Em alta", sem anúncios.

É um `WKWebView` (o motor do Safari) apontado pro YouTube com uma camada de
CSS/JavaScript que remove tudo o que não é seu conteúdo. Não usa API do Google,
não precisa de chave, não precisa de configuração: é só entrar com sua conta.

## O que ele faz

- **Barra lateral nativa** com Inscrições, Assistir mais tarde, Histórico e Playlists.
- **Sem Shorts**: shelves, itens do feed, aba de canal, links e a página `/shorts` (redireciona pras Inscrições).
- **Sem recomendações**: página inicial, Em alta, coluna "A seguir", telas finais, overlay de pausa e autoplay do próximo vídeo (sempre desligado).
- **Sem anúncios**: bloqueio de domínios de ads (regras de conteúdo do WebKit) + pulador de anúncios no player (silencia, avança e clica em "Pular").
- **Sem poluição**: barra superior, menu lateral, banners de Premium, merch, ingressos, painéis de "contexto".
- Comentários ficam **ocultos por padrão**; `Exibir › Mostrar comentários` (⌘⇧C) liga.
- Links externos (descrição, comentários) abrem no seu navegador padrão.
- Login fica salvo entre aberturas (cookies persistentes do WebKit).

## Compilar

Precisa do Xcode (ou Command Line Tools) com Swift 5.9+.

```bash
./build.sh
```

Gera `dist/Tubo.app`. Pra instalar direto em `/Applications`:

```bash
./build.sh --install
```

Também dá pra abrir a pasta no Xcode (`File › Open…` no `Package.swift`) e rodar com ⌘R.

## Atalhos

| Atalho | Ação |
|---|---|
| ⌘1 … ⌘4 | Inscrições, Mais tarde, Histórico, Playlists |
| ⌘[ / ⌘] | Voltar / Avançar |
| ⌘R | Recarregar |
| ⌘⇧C | Mostrar/ocultar comentários |
| ⌘⇧O | Abrir a página atual no navegador |
| Espaço, K, F, J, L, ←, → | Atalhos do próprio player do YouTube |

## Onde mexer

- `Sources/Tubo/Injection.swift`: todo o CSS e JS injetados. Se o YouTube mudar
  o nome de algum elemento e algo voltar a aparecer, é aqui que se ajusta.
- `Sources/Tubo/WebViewModel.swift`: WebView, navegação, bloqueio de URLs, login.
- `Sources/Tubo/ContentView.swift`: barra lateral e toolbar.

## Limitações conhecidas

- O YouTube muda o HTML com frequência; filtros por seletor podem precisar de ajuste de tempos em tempos.
- O pulador de anúncios atua *depois* que o anúncio começa (fração de segundo); não impede a requisição.
  O YouTube pode, em algum momento, mostrar o aviso de bloqueador de anúncios. Se isso acontecer,
  remova as regras de `contentRules` em `Injection.swift` e deixe só o pulador.
- Não há busca: a ideia é ver só o que você já assina. Se quiser procurar algo, use ⌘⇧O pra abrir no navegador.
