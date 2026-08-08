---
title: "Além do Vibe Coding: A minha experiência com Spec-Driven Development e o GitHub Spec Kit"
date: 2026-05-26
tags: [ai, software-architecture, spec-driven-development, github-spec-kit, github-copilot, developer-productivity, enterprise-software]
summary: "O vibe coding funciona em protótipos simples, mas torna-se difícil de gerir em projetos empresariais. Mostro como a adoção do Spec-Driven Development (SDD) trouxe estrutura e regras ao nosso fluxo com IA."
slug: beyond-vibe-coding-spec-driven-development
lang: pt
coverImage: /images/profile.jpg
---

Durante muito tempo, o principal estrangulamento no desenvolvimento de software era a velocidade de escrita. Otimizávamos atalhos de teclado, criávamos macros no IDE e usávamos geradores de código repetitivo.

Hoje, com assistentes como o GitHub Copilot, um LLM gera centenas de linhas em segundos. Escrever código deixou de ser a limitação principal. Os desafios reais passaram a ser a **clareza, a intenção e os limites**.

Gerar código a partir de prompts vagos leva ao que a indústria chama de **"vibe coding"**: escrever um prompt, inspecionar o resultado, fazer ajustes, pedir outra alteração e esperar que tudo funcione. Embora seja prático em projetos pessoais e protótipos rápidos, o método falha em bases de código empresariais existentes (brownfield).

Há pouco tempo, apresentei uma tech talk na GlinttGlobal sobre a nossa transição para além do vibe coding. Este artigo resume como adotámos o **Spec-Driven Development (SDD)** com o **GitHub Spec Kit**, o que funcionou bem, os desafios que encontrámos e por que motivo escrever especificações antes do código torna a IA muito mais fiável.

---

## O problema do vibe coding

Passar diretamente de um prompt vago para o código obriga a IA a fazer suposições. Em projetos simples isso não cria problemas visíveis, mas em ambientes complexos surgem dificuldades claras:

1. **Requisitos ambíguos**: Prompts como *"adicionar registo de auditoria"* deixam perguntas fundamentais sem resposta. O que deve ser registado, onde e com que estrutura?
2. **Casos limite ignorados**: Os LLMs focam-se no caminho principal. Raramente tratam falhas de rede, impasses na base de dados ou payloads inválidos a menos que isso seja pedido explicitamente.
3. **Decisões ocultas**: Na ausência de detalhes, a IA preenche lacunas com valores padrão que nem sempre correspondem às regras do projeto.
4. **Desvio arquitetural**: Sem regras explícitas, a IA pode introduzir bibliotecas não aprovadas ou padrões que entram em conflito com o código existente.
5. **Perda de contexto**: Quando o código nasce diretamente de conversas no chat, a fundamentação das decisões perde-se. A intenção fica guardada no histórico em vez do repositório.
6. **Trabalho redundante**: Quando os requisitos finais são esclarecidos, partes significativas do código gerado acabam por ser deitadas fora.

O ciclo típico de vibe coding funciona assim:

![O Problema do Vibe Coding](/images/posts/vibe-coding-problem.svg)

---

## O que é o Spec-Driven Development?

O **Spec-Driven Development** é uma abordagem onde a equipa define os requisitos e as restrições de uma funcionalidade antes de escrever código. Em vez de um documento estático em PDF, a especificação fica no repositório, em controlo de versões, servindo de contexto para programadores e agentes de IA.

Como costumo referir à minha equipa:
> *"Não se trata de documentação por formalismo. É documentação como contexto operacional para humanos e IA."*

O SDD baseia-se em três pilares:
* **Foco na intenção**: Definir o comportamento e os limites antes dos detalhes de implementação.
* **Refinamento por fases**: Avançar em etapas claras em vez de tentar gerar a funcionalidade num único prompt.
* **Regras explícitas**: Definir limites claros que a IA não pode ultrapassar.

### O que o SDD não é

A palavra "especificação" por vezes sugere processos pesados. Convém clarificar:
* **Não é Waterfall**: As especificações são escritas de forma incremental por funcionalidade, não num documento longo para os meses seguintes.
* **Não é burocracia**: Não substitui o critério técnico da equipa, apenas dá direção ao trabalho.
* **Não é uma solução mágica**: Não garante código sem erros, mas reduz substancialmente o espaço para falhas de interpretação.

---

## Como aplicámos o GitHub Spec Kit

Para colocar esta metodologia em prática usámos o [GitHub Spec Kit](https://speckit.org/), um conjunto de ferramentas open-source integrado no repositório.

O Spec Kit funciona no próprio projeto e liga-se a ferramentas como o GitHub Copilot Chat. O trabalho é dividido em seis passos, com cada passo a gerar um ficheiro Markdown na pasta `specs/`:

![Fluxo de Trabalho do GitHub Spec Kit](/images/posts/speckit-workflow.svg)

Cada comando mapeia para um artefacto específico em `.specify/memory/` ou `specs/001-feature/`:

| Comando | Ficheiro gerado | Objetivo |
| :--- | :--- | :--- |
| `/speckit.constitution` | `constitution.md` | Define regras do projeto, segurança e convenções de código. |
| `/speckit.specify` | `spec.md` | Regista user stories, critérios de aceitação e requisitos funcionais. |
| `/speckit.clarify` | Registo no chat | Pede à IA para identificar casos limite em falta antes do desenvolvimento. |
| `/speckit.plan` | `plan.md` | Define a abordagem técnica, ficheiros afetados, modelos e contratos. |
| `/speckit.tasks` | `tasks.md` | Divide o plano numa lista sequencial de tarefas. |
| `/speckit.implement` | Código e testes | Gera a implementação orientada pelo plano e pela constituição. |

---

## A Constituição: Garantir as regras da equipa

O ficheiro `constitution.md` é o elemento mais determinante deste processo.

Em projetos empresariais existem normas obrigatórias: políticas de segurança, regras de conformidade, exigências de testes e restrições na stack tecnológica. Sem esta orientação, o LLM sugere bibliotecas não autorizadas, escreve testes em frameworks não utilizadas ou ignora validações de segurança.

> *"Sem uma constituição, a IA improvisa. Com uma constituição, trabalha dentro das regras da equipa."*

Na constituição do nosso projeto definimos regras como:
* **Testes unitários**: Toda a lógica de negócio nova deve ter testes unitários na framework em uso.
* **Segurança**: Não permitir credenciais ou chaves no código e validar permissões nos endpoints de alteração de dados.
* **Arquitetura**: Respeitar a estrutura de Clean Architecture, sem aceder à base de dados a partir dos controladores ou da interface.
* **Dependências**: Não adicionar novos pacotes sem validação prévia.

Quando a IA elabora um plano ou gera código, valida as propostas contra estas regras. Se um plano sugerir a introdução de uma nova biblioteca não aprovada, a constituição bloqueia essa decisão antes da implementação.

---

## SDD em bases de código existentes (brownfield)

A maioria das demonstrações de IA foca-se na criação de aplicações simples a partir do zero. No entanto, a realidade do trabalho diário envolve bases de código maduras, com histórico, dívida técnica e convenções estabelecidas.

Em projetos brownfield, o SDD traz vantagens claras:
* **Respeito pelas convenções**: A IA analisa o estilo de tratamento de erros ou registo de logs e escreve código alinhado com a estrutura existente.
* **Revisões auditáveis**: Com o `spec.md` e o `plan.md` no repositório, quem faz revisão de código valida a implementação contra o plano acordado, sem ter de adivinhar intenções num diff extenso.
* **Refatoração segura**: Ao alterar módulos antigos, a especificação regista o comportamento atual e as novas restrições, evitando regressões.

---

## O que funcionou e quais foram as dificuldades

A mudança de hábitos de trabalho traz sempre aprendizagens. Estes foram os resultados observados no terreno.

### O que funcionou
* **Maior precisão à primeira tentativa**: Com requisitos e regras arquiteturais claras, o código gerado exigiu muito menos correções.
* **Menos ciclos de prompts**: Reduzimos o tempo gasto a corrigir a IA por ter esquecido regras ou parâmetros do projeto.
* **Alinhamento antecipado**: Discutir o `spec.md` e o `plan.md` num Pull Request antes de gerar código permitiu corrigir erros de desenho quando a alteração ainda era simples.
* **Tarefas bem delimitadas**: O ficheiro `tasks.md` ajudou a organizar os passos de implementação e a isolar trabalho independente.

### Dificuldades encontradas
* **Custo inicial em tarefas pequenas**: Escrever a especificação, responder a clarificações e gerar o plano não compensa numa correção rápida de dez minutos.
* **Resistir ao impulso de programar logo**: Requer disciplina para parar, descrever requisitos e rever o plano antes de abrir os ficheiros de código.
* **Necessidade de rever o plano**: Os planos gerados pela IA exigem validação humana atenta. Aceitar um plano sem revisão automatiza eventuais falhas.
* **Manutenção das especificações**: Se os requisitos mudarem a meio do trabalho, é necessário atualizar a especificação e o plano para manter o contexto da IA atualizado.

### Recomendações práticas
1. **Ajustar o processo à complexidade**: Usar SDD completo em funcionalidades complexas ou com impacto arquitetural. Reduzir a formalidade em alterações pequenas.
2. **Evoluir a constituição**: Adicionar regras à medida que se identificam novos padrões ou erros recorrentes.
3. **Manter o controlo no programador**: O SDD é um desenvolvimento guiado. O programador define a arquitetura e valida os resultados; a IA executa as tarefas.

---

## Outras ferramentas baseadas em especificações

O GitHub Spec Kit insere-se num movimento mais amplo da indústria no sentido de orientar a IA por especificações:

* **Kiro (AWS)**: Ambiente de desenvolvimento baseado em VS Code que integra especificações, regras globais e automações no próprio editor.
* **BMAD**: Framework open-source que atribui papéis ágeis a agentes de IA (Product Manager, Arquiteto, QA) para gerar especificações e histórias antes de escrever código.
* **OpenSpec**: Formato aberto para definir especificações de software num padrão legível por máquinas.

---

## Como começar na tua equipa

Não é necessário alterar todo o fluxo de trabalho no primeiro dia. Uma transição gradual traz melhores resultados:

![Modelo de Maturidade de Adoção do SDD](/images/posts/maturity-model.svg)

Um bom ponto de partida é o Nível 2 ou 3: criar uma constituição com as regras essenciais do projeto e escrever uma especificação simples em Markdown para a funcionalidade seguinte. Avaliar o código gerado, ajustar as regras e evoluir a partir daí.

---

## Conclusão

À medida que os modelos de IA ficam mais rápidos, a velocidade de escrita de código deixa de ser o principal fator diferenciador. O valor principal está em definir requisitos com clareza, estabelecer limites arquiteturais e manter processos de validação rigorosos.

O Spec-Driven Development oferece uma forma estruturada de trabalhar com assistentes de IA. Ao escrever especificações primeiro, garantimos que a IA produz software alinhado com as regras e expectativas da equipa.

---

### Links e referências
- [Página oficial do GitHub Spec Kit](https://speckit.org/)
- [Repositório do GitHub Spec Kit](https://github.com/github/spec-kit)
- [Microsoft Learn: Spec-Driven Development para Programadores Empresariais](https://learn.microsoft.com/en-us/training/modules/spec-driven-development-github-spec-kit-enterprise-developers/)
- [GitHub Blog: Spec-Driven Development com IA](https://github.blog/ai-and-ml/generative-ai/spec-driven-development-with-ai-get-started-with-a-new-open-source-toolkit/)
- [Documentação do Kiro (AWS)](https://kiro.dev/docs/)

---

*Baseado numa tech talk interna apresentada na GlinttGlobal.*
