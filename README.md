# Tubo

App pra **macOS e Windows** pra assistir **só os vídeos dos canais que você segue** no YouTube,
logado na sua conta, sem Shorts, sem recomendações, sem "Em alta", sem anúncios.

É o motor do navegador do sistema (WebKit no Mac, WebView2/Edge no Windows) apontado
pro YouTube com uma camada de CSS/JavaScript que remove tudo o que não é seu conteúdo.
Não usa API do Google, não precisa de chave, não precisa de configuração: é só entrar com sua conta.

## Baixar

Na página de [Releases](https://github.com/zaysauro/tubo/releases):

- **Windows**: `Tubo.exe` (arquivo único, não precisa instalar nada). Na primeira abertura o
  SmartScreen pode avisar que o app não é assinado: clique em *Mais informações › Executar assim mesmo*.
  Precisa do WebView2 Runtime, que já vem com o Microsoft Edge no Windows 10/11.
- **macOS**: `Tubo-macos.zip`. Descompacte e arraste pra Aplicativos. Como o app não é assinado
  pela Apple, na primeira vez clique com o botão direito › *Abrir*.

## O que ele faz

- **Barra lateral nativa** com Inscrições, Assistir mais tarde, Histórico e Playlists.
- **Sem Shorts**: shelves, itens do feed, aba de canal, links e a página `/shorts` (redireciona pras Inscrições).
- **Sem recomendações**: página inicial, Em alta, coluna "A seguir", telas finais, overlay de pausa e autoplay do próximo vídeo (sempre desligado).
- **Sem anúncios**: bloqueio de domínios de ads (regras de conteúdo do WebKit) + pulador de anúncios no player (silencia, avança e clica em "Pular").
- **Sem poluição**: barra superior, menu lateral, banners de Premium, merch, ingressos, painéis de "contexto".
- Comentários ficam **ocultos por padrão**; `Exibir › Mostrar comentários` (⌘⇧C) liga.
- **Busca** nativa na barra superior (⌘F), com resultados limpos: sem Shorts, anúncios e prateleiras de "Para você".
- **Modo teatro** (⌘T, macOS): esconde a barra lateral e põe o player na largura toda.
  A tecla `t` do próprio player também funciona e fica sincronizada.
- **Fila** (macOS): passe o mouse sobre um vídeo e clique em **+ Fila**, ou use ⌘E na página do vídeo.
  Os vídeos tocam em sequência, a fila fica salva, dá pra reordenar arrastando e remover com Delete
  ou pelo menu de contexto.
- Links externos (descrição, comentários) abrem no seu navegador padrão.
- Login fica salvo entre aberturas (cookies persistentes do WebKit).

## Compilar

### macOS

Precisa do macOS 15 ou mais novo e do Xcode (ou Command Line Tools) com Swift 5.9+.

```bash
./build.sh
```

Gera `dist/Tubo.app`. Pra instalar direto em `/Applications`:

```bash
./build.sh --install
```

Também dá pra abrir a pasta no Xcode (`File › Open…` no `Package.swift`) e rodar com ⌘R.

### Windows

Precisa do [.NET 8 SDK](https://dotnet.microsoft.com/download). Gera um `Tubo.exe` único em `out/`:

```powershell
dotnet publish windows/Tubo/Tubo.csproj -c Release -o out
```

### GitHub Actions

Todo push em `main` compila as duas versões (artefatos na aba *Actions*). Uma tag `v*`
publica uma Release com `Tubo.exe`, `Tubo-windows-x64.zip` e `Tubo-macos.zip`:

```bash
git tag v1.0.1 && git push origin v1.0.1
```

## Atalhos

| Ação | macOS | Windows |
|---|---|---|
| Inscrições, Mais tarde, Histórico, Playlists | ⌘1 … ⌘4 | Ctrl+1 … Ctrl+4 |
| Voltar / Avançar | ⌘[ / ⌘] | Alt+← / Alt+→ |
| Recarregar | ⌘R | F5 ou Ctrl+R |
| Mostrar/ocultar comentários | ⌘⇧C | Ctrl+Shift+C |
| Buscar | ⌘F | |
| Modo teatro | ⌘T | |
| Adicionar/remover vídeo atual da fila | ⌘E | |
| Reproduzir fila / Próximo da fila | ⌘⇧P / ⌘⇧N | |
| Abrir a página atual no navegador | ⌘⇧O | Ctrl+Shift+O |
| Player (play, tela cheia, avançar…) | Espaço, K, F, J, L, ←, → | iguais |

No Windows, "Mostrar comentários", "Entrar" e "Sair da conta" ficam no botão **⋯** da barra superior.

## Onde mexer

- `shared/tubo.css` e `shared/tubo.js`: **todo o CSS e JS injetados, usados pelas duas versões.**
  Se o YouTube mudar o nome de algum elemento e algo voltar a aparecer, é aqui que se ajusta.
  O `build.sh` regenera `Sources/Tubo/InjectionAssets.swift` a partir deles; o projeto Windows
  embute os arquivos direto.
- macOS: `Sources/Tubo/WebViewModel.swift` (WebView, navegação, bloqueio de URLs, login) e
  `Sources/Tubo/ContentView.swift` (barra lateral e toolbar).
- Windows: `windows/Tubo/MainWindow.xaml(.cs)` (janela, navegação, bloqueio, tela cheia) e
  `windows/Tubo/Injection.cs` (hosts permitidos e filtros de anúncios).

## Limitações conhecidas

- O YouTube muda o HTML com frequência; filtros por seletor podem precisar de ajuste de tempos em tempos.
- O pulador de anúncios atua *depois* que o anúncio começa (fração de segundo); não impede a requisição.
  O YouTube pode, em algum momento, mostrar o aviso de bloqueador de anúncios. Se isso acontecer,
  remova as regras de `contentRules` em `Injection.swift` (Mac) / `AdFilters` em `Injection.cs` (Windows)
  e deixe só o pulador.
- Os executáveis não são assinados (sem conta de desenvolvedor Apple/Microsoft), daí os avisos na primeira abertura.
- Não há busca: a ideia é ver só o que você já assina. Se quiser procurar algo, use ⌘⇧O pra abrir no navegador.
