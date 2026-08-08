---
title: "Vibe coding de um blog em Blazor WASM: zero código manual"
date: 2026-03-19
tags: [blazor, webassembly, ai, dotnet10]
summary: "Como construí este blog estático em Blazor WebAssembly usando agentes de IA, Claude Opus 4.6 e GPT-5.3-codex sem escrever código de aplicação manualmente."
slug: vibe-coding-blazor-blog
lang: pt
coverImage: /images/profile.jpg
---

**TL;DR:** Construí este blog estático com Blazor WebAssembly (.NET 10) em vez de Hugo. A aplicação foi criada através de vibe coding com agentes de IA (Claude 4.6 Opus, GPT-5.3-codex e Gemini), recorrendo ao Microsoft Docs MCP para aceder à documentação de .NET 10. A publicação é feita automaticamente no GitHub Pages.

*Este artigo assume alguma familiaridade com .NET, geradores de sites estáticos e assistentes de código com IA.*

## O problema: porquê não usar o Hugo?

Para criar um blog estático hoje, o Hugo, o Next.js ou o Astro são opções comuns. São ferramentas rápidas e funcionam bem.

Como programador de .NET, queria experimentar outra abordagem. Uso Blazor regularmente em aplicações server-side, mas ainda não tinha explorado a fundo o Blazor WebAssembly (WASM). Criar um blog cliente-side foi o pretexto ideal para testar o WASM no .NET 10 diretamente no browser.

## A solução: vibe coding da arquitetura

![Fluxo de arquitetura dos Agentes](/images/posts/vibe-coding-workflow.svg)

A principal diferença neste projeto é a forma como foi construído. Em vez de escrever o código à mão, usei vibe coding com agentes de IA.

### Passo 1: A fase de planeamento

Comecei no modo "Plan" do Copilot. Com o Claude Opus 4.6, defini os requisitos principais: um tema escuro (vermelho, preto e violeta .NET), suporte bilingue (PT/EN), artigos em Markdown e a utilização de local storage para gerir o idioma.

O agente analisou a workspace e criou um ficheiro de especificação (`plan-joaoDotNetBlog.prompt.md`), detalhando a integração entre a app Blazor, o parser Markdig e os ficheiros de localização `.resx`.

### Passo 2: A fase de execução

Com o plano definido, executei o prompt com o GPT-5.2-codex e o GPT-5.3-codex. Para evitar chamadas de API incorretas, configurei o Microsoft Docs MCP (Model Context Protocol) para que o agente consultasse a documentação oficial do .NET 10 e do Blazor WASM antes de escrever o código.

Utilizei o Gemini para discutir opções de arquitetura. Os agentes recorreram também à skill `frontend-skills` da Anthropic para organizar o CSS e componentes responsivos, e à skill `image-enhancer` para otimizar as imagens geradas.

Este é o excerto de código que processa o Markdown no cliente através do Markdig:

```csharp
// Gerado pela IA: processamento do markdown do lado do cliente
var pipeline = new MarkdownPipelineBuilder()
    .UseAdvancedExtensions()
    .UsePragmaLines()
    .Build();
    
var htmlContent = Markdown.ToHtml(rawMarkdownText, pipeline);
```

### Passo 3: Implementação

O site fica alojado no GitHub Pages. Para evitar ter um backend a correr, criei uma ferramenta de consola (`JoaoDotNet.Blog.Tools`) que é executada no CI/CD para analisar os ficheiros Markdown e gerar os ficheiros de índice em JSON (`posts-index.json`).

Este workflow do GitHub Actions compila a app Blazor, gera o índice e publica o site no GitHub Pages:

```yaml
# .github/workflows/deploy.yml
name: Deploy to GitHub Pages

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: 10.0.x

      - name: Restore
        run: dotnet restore JoaoDotNet.Blog.sln

      - name: Generate post index
        run: dotnet run --project src/JoaoDotNet.Blog.Tools --configuration Release

      - name: Publish
        run: dotnet publish src/JoaoDotNet.Blog/JoaoDotNet.Blog.csproj -c Release -o publish

      - name: Ensure .nojekyll
        run: touch publish/wwwroot/.nojekyll

      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: publish/wwwroot

  deploy:
    runs-on: ubuntu-latest
    needs: build
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - name: Deploy
        id: deployment
        uses: actions/deploy-pages@v4
```

### Passo 4: Métricas com o Umami

Para acompanhar as estatísticas de acesso, evitei o Google Analytics para reduzir o peso da página e respeitar a privacidade dos leitores. Optei pelo Umami, uma alternativa de código aberto fácil de integrar. Funciona com uma tag de script leve e recolhe métricas básicas sem identificar os utilizadores.

## Compromissos e limitações

Esta abordagem envolve dois compromissos principais:

1. Tamanho inicial do carregamento: Ao contrário de um gerador estático em HTML, o Blazor WASM descarrega o runtime do .NET para o browser, ocupando cerca de 4 MB no primeiro acesso. O ficheiro fica em cache para visitas seguintes, mas o arranque inicial é mais lento.
2. SEO em rotas bilingues: A aplicação guarda o idioma escolhido no `localStorage` e recarrega a página em vez de utilizar rotas separadas no URL (como `/pt/` ou `/en/`). Isto simplifica o encaminhamento no Blazor, mas faz com que os motores de busca indexem apenas o idioma padrão (Português). Para um blog pessoal partilhado essencialmente no LinkedIn e no GitHub, é um compromisso aceitável.

## Conclusão

Criar este blog sem escrever código de aplicação à mão mostrou a utilidade de orientar a IA com especificações claras. Ao focar a atenção nos requisitos, no plano de arquitetura e na documentação oficial, é possível orientar os agentes enquanto concentramos o tempo no design, na estrutura e na experiência do utilizador.

## Leitura adicional
- [Microsoft Learn: ASP.NET Core Blazor WebAssembly](https://learn.microsoft.com/en-us/aspnet/core/blazor/)
- [Model Context Protocol (MCP)](https://modelcontextprotocol.io/)
- [Markdig - Markdown processor for .NET](https://github.com/xoofx/markdig)