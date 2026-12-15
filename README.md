# Prêmios da Turma 2026 — Votação de Perfumes

Página de votação de perfumes entre amigos, no formato de premiação (um
vencedor por categoria), inspirado nos Awards do Fragrantica. Site estático
(sem build), banco de dados no Supabase.

## Como funciona
- Para votar, informa e-mail (sem senha) e, na primeira vez, o sexo — o sexo
  fica travado depois de definido (nenhuma policy de update/delete na tabela
  `pessoas`, então não dá pra mudar via API).
- O painel principal mostra um card por categoria (ex.: Melhor Perfume
  Masculino, Feminino, Nicho, de Grife, e as duas categorias cruzadas —
  "Mulheres escolhem" / "Homens escolhem"). Cada card mostra quantos
  concorrentes tem e quantos votos já foram registrados.
- Ao clicar num card, abre a lista de concorrentes daquela categoria
  (com busca por nome/marca), ordenada pelo número de votos. Um clique no
  concorrente registra o voto — um voto por pessoa por categoria, dá pra
  trocar depois (substitui o voto anterior).
- Categorias com sexo_restrito ("Mulheres escolhem..." / "Homens
  escolhem...") só aceitam voto de quem tem o sexo correspondente; quem não
  pode votar ainda assim vê o resultado. **Essa restrição hoje só é aplicada
  no front-end** — ver observação em `schema.sql` sobre travar isso também
  via RLS no banco (pendente de aprovação por mexer em dados reais).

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
