# Prêmios da Turma 2026 — Votação de Perfumes

Página de votação de perfumes entre amigos, no formato de premiação (um
vencedor por categoria), inspirado nos Awards do Fragrantica. Site estático
(sem build), banco de dados no Supabase.

## Como funciona
- Para votar, informa e-mail (sem senha) e, na primeira vez, o sexo — o sexo
  fica travado depois de definido (nenhuma policy de update/delete na tabela
  `pessoas`, então não dá pra mudar via API).
- O painel principal mostra um card por categoria (ex.: Melhor Perfume
  Masculino, Feminino, Nicho, Designer, e as duas categorias cruzadas —
  "Mulheres escolhem" / "Homens escolhem"). Cada card destaca até três perfumes com votos no ranking geral da categoria, em tamanho decrescente, com o líder à esquerda.
- Ao clicar num card, abre a lista de concorrentes daquela categoria
  (com busca por nome/marca), ordenada por votos ativos em ordem decrescente, com desempate por nome. Cada e-mail pode votar em vários perfumes por categoria, uma vez por perfume. É possível retirar e reativar cada voto separadamente.
- Categorias com sexo_restrito ("Mulheres escolhem..." / "Homens
  escolhem...") só aceitam voto de quem tem o sexo correspondente; quem não
  pode votar ainda assim vê o resultado. Essa restrição é aplicada tanto no
  front-end quanto via RLS no banco (policy em `votos`), então não dá pra
  burlar chamando a API direto.

## Stack
- Front-end: HTML/CSS/JS puro (`index.html`), sem build — funciona direto no
  Vercel, Netlify ou GitHub Pages.
- Back-end: Supabase (Postgres + Row Level Security). Tabelas: `perfumes`,
  `pessoas`, `categorias`, `indicacoes` (concorrentes de cada categoria) e
  `votos`. Schema de referência em `schema.sql`.

## Deploy
1. Importe este repositório em [vercel.com/new](https://vercel.com/new)
   (login com GitHub, "Add New Project", escolhe este repo).
2. Não precisa configurar nada (é site estático puro) — clica em "Deploy".
3. Pronto, fica no ar com deploy automático a cada push.

## Rodar localmente
Basta abrir o `index.html` num navegador, ou `python3 -m http.server` na pasta.

## Versão 5.0

O catálogo público usa a função catalogo_2026 e fica no navegador por 15 minutos. O ranking consulta ranking_2026 ao abrir cada categoria. Apenas votos ativos entram no total. A página carrega os votos pessoais com filtro de e-mail.

Os PNGs do Storage continuam disponíveis na confirmação. A listagem usa WebP de até 320 px em assets/webp-v5, com o mesmo nome-base do PNG. O navegador tenta o original se faltar a miniatura. Para substituir uma imagem em cache anual, use um nome novo ou altere o diretório versionado e o cabeçalho em vercel.json.

A função limitar_votos_2026 recusa gravações simultâneas e novas alterações quando o e-mail já tem 60 registros de voto atualizados no último minuto. O endereço informado não é autenticado. O limite não impede abuso com e-mails diferentes.
