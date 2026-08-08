---
title: "Dominar a Harness Engineering: Transformar Modelos de IA em Agentes Imparáveis"
date: 2026-08-02
tags: [ai, harness-engineering, agentes, llm, prompt-engineering, produtividade-developer]
summary: "Um modelo de IA por si só é apenas autocomplete rápido. Para criar um agente eficaz, precisa de um harness. Veja como construir harnesses práticos e obter resultados consistentes."
slug: mastering-harness-engineering
lang: pt
coverImage: /images/posts/harness-engineering-cover.svg
---

Um modelo de IA isolado apenas prevê o próximo token: é autocomplete avançado. Para transformar esse modelo num agente capaz de concluir tarefas reais, precisa de um harness.

## O que é um harness?

Pense no modelo de IA como o motor de um carro. Um motor isolado não leva ninguém a lado nenhum. O harness é tudo o que é construído à volta dele: rodas, volante, bancos e painel de instrumentos. Na IA, o harness do agente é a infraestrutura de código que envolve o Large Language Model (LLM) para transformar geração de texto em trabalho prático.

![Analogia Motor vs Harness](/images/posts/harness-engine-analogy.svg)

O harness define como o agente acede a ferramentas, carrega contexto, executa tarefas em ciclo e avalia os seus próprios resultados. Harness engineering é o trabalho de desenhar e ajustar essa infraestrutura para tornar os agentes fiáveis.

Eis cinco práticas essenciais para construir melhores harnesses:

---

## 1. Equilibrar controlos feedforward e feedback

Um bom harness usa dois tipos de controlo para manter o agente alinhado:

* **Guias (Controlos feedforward):** Orientam o agente *antes* de ele agir. Incluem instruções de sistema, regras de estilo de código e modelos de arquitetura.
* **Sensores (Controlos feedback):** Analisam o resultado *depois* da execução para o agente corrigir falhas. Os sensores computacionais usam linters e suites de testes; os sensores inferenciais usam revisões de código por LLM.

Combinar guias e sensores ajuda o agente a corrigir erros antes da revisão humana.

---

## 2. Criar um ciclo de gerador e avaliador

Os agentes de IA avaliam mal o próprio trabalho. Tendem a aprovar código medíocre sem hesitar. A solução passa por separar o agente que produz do agente que valida.

![Ciclo Gerador-Avaliador](/images/posts/harness-generator-evaluator.svg)

Defina critérios concretos e testáveis para o Avaliador. Quando o Gerador produz algo, o Avaliador revê o resultado, regista falhas e devolve o trabalho para correção até cumprir todos os requisitos.

---

## 3. Usar revelação progressiva e empatia com o agente

Carregar toda a documentação e contexto no arranque da conversa satura a janela de contexto. Em vez disso, use **revelação progressiva**: organize o contexto em skills modulares ou chamadas de integração (como GitHub ou Notion), garantindo que o agente só carrega o que precisa na altura certa.

Para validar o harness, aplique **empatia com o agente**: analise exatamente as instruções e ferramentas disponíveis para o agente nesse momento. Se não conseguisse fazer o trabalho apenas com essas informações, o agente também não vai conseguir.

---

## 4. Definir contratos de sprint para tarefas complexas

Entregar um prompt gigante para um projeto com vários passos faz com que o agente perca o rumo. Divida o trabalho em sprints curtos.

![Contratos de Sprint](/images/posts/harness-sprint-contract.svg)

Antes de começar a gerar código, coloque o Gerador e o Avaliador a definir um **contrato de sprint**: um acordo claro sobre o que vai ser feito e quais os testes que determinam a conclusão. Isto garante que o agente se foca no objetivo sem se perder em detalhes irrelevantes.

---

## 5. Simplificar o harness à medida que os modelos evoluem

Harness engineering exige ajustes constantes. Quando o agente falha repetidamente no mesmo ponto, ajuste as instruções, o contexto ou as ferramentas.

À medida que os modelos de linguagem evoluem, algumas partes do harness tornam-se redundantes. Mecanismos criados para contornar falhas de contexto em modelos antigos podem atrasar modelos mais recentes. Remova código de suporte assim que o modelo base já não precisar dele.

---

## Harness engineering nas ferramentas do dia a dia

A maioria das ferramentas modernas de desenvolvimento com IA são harnesses construídos à volta de modelos base:

* **VS Code Agent Mode e GitHub Copilot App:** Combinam contexto do projeto (AST, diffs de Git, `copilot-instructions.md`) com diagnósticos do terminal e erros de LSP para aplicar correções automáticas.
* **Claude Code:** Utiliza ferramentas Unix padrão (`bash`, `ripgrep`), servidores Model Context Protocol (MCP) e cache de prompts para manter a execução rápida na linha de comandos.
* **OpenAI Codex:** Utiliza um servidor de aplicações JSON-RPC, ambientes isolados (sandboxes) e validações automáticas para executar código com segurança.
* **Google Antigravity (IDE e CLI `agy`):** Utiliza o Antigravity Harness no desktop e no terminal, permitindo que um agente principal gira fluxos de trabalho multi-agente e carregue skills em paralelo.

Se escreve um ficheiro `AGENTS.md`, liga um servidor MCP ou configura testes em segundo plano para o seu agente, está a praticar harness engineering.

---

## Conclusão

Um harness bem desenhado é o que separa experiências simples de prompts de fluxos de trabalho autónomos e fiáveis. Foque-se em guias claros, ciclos de avaliação exigentes, contexto progressivo e simplificação contínua.

O modelo fornece a capacidade de raciocínio. O harness transforma esse raciocínio em trabalho útil.
