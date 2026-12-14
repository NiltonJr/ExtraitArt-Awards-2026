# Prêmios da Turma — Votação de Perfumes

Página de votação de perfumes entre amigos, estilo Fragrantica. Site estático
(sem build), banco de dados no Supabase.

## Como funciona
- Qualquer pessoa pode adicionar um perfume (nome, marca, imagem opcional).
- Para votar, informa e-mail (sem senha) e, na primeira vez, o sexo — o sexo
  fica travado depois de definido (nenhuma policy de update/delete na tabela
  `pessoas`, então não dá pra mudar via API).
- Nota de 1 a 10 por perfume, dá pra atualizar o próprio voto depois.
- Cada card mostra a média geral e a média separada por sexo (♂/♀), e o
  ranking é ordenado pela média geral — igual aos Awards do Fragrantica.

## Stack
- Front-end: HTML/CSS/JS puro (`index.html`), sem build — funciona direto no
  Vercel, Netlify ou GitHub Pages.
- Back-end: Supabase (Postgres + Row Level Security), schema em `schema.sql`.

## Deploy
1. Importe este repositório em [vercel.com/new](https://vercel.com/new)
   (login com GitHub, "Add New Project", escolhe este repo).
2. Não precisa configurar nada (é site estático puro) — clica em "Deploy".
3. Pronto, fica no ar com deploy automático a cada push.

## Rodar localmente
Basta abrir o `index.html` num navegador, ou `python3 -m http.server` na pasta.
