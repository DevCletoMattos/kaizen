# Changelog

Todas as mudanças relevantes deste projeto são registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Não lançado]

### Adicionado
- Documentação inicial do projeto: README, contexto, requisitos, arquitetura, design system, segurança, testes, release e guia de contribuição.
- Projeto Flutter base: tema claro e escuro, rotas das 3 telas, tela inicial com estado vazio e formulário com validação do nome.
- Cálculo da sequência atual e da melhor sequência, com testes.
- Guias de desenvolvimento Android e iOS.
- Hábitos salvos no aparelho com SQLite: criar um hábito pelo nome, ver a lista real com a sequência atual e marcar ou desmarcar o check-in de hoje.
- Tela de detalhe do hábito: sequência atual, melhor sequência, check-ins do mês e calendário mensal em que dá para marcar ou desmarcar dias passados.
- Logo do Kaizen desenhado em código a partir do SVG oficial e ícone do app novo no Android (incluindo ícone adaptativo) e no iOS.
- Splash de abertura: nativa no Android e no iOS (clara e escura) e animação curta em que o arco e a seta do logo crescem e o nome aparece.
- Escolha de ícone e cor ao criar um hábito, com o ícone já na cor escolhida e nomes em português para o leitor de tela.
- Editar nome, ícone e cor de um hábito e excluir um hábito com confirmação, pela tela de detalhe. Excluir apaga também os check-ins.
- Tela Hoje no estilo do Figma: data e frase no topo, faixa da semana com os dias em que algum hábito foi feito, card "Seu ritmo de hoje" com a porcentagem e a barra de progresso, e a contagem "N dias de constância" em cada hábito.

<!--
Modelo para cada versão:

## [0.1.0] - AAAA-MM-DD

### Adicionado
- Novas funcionalidades.

### Alterado
- Mudanças em funcionalidades existentes.

### Corrigido
- Correções de bugs.

### Removido
- Funcionalidades removidas.

E no fim do arquivo, os links de comparação:
[Não lançado]: https://github.com/DevCletoMattos/kaizen/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/DevCletoMattos/kaizen/releases/tag/v0.1.0
-->
