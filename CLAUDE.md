# CLAUDE.md — Cíntia Silva Barbearia

Contexto para o Claude Code. O README tem os detalhes de arranque, arquitetura e padrões; este ficheiro resume o essencial, as convenções e o ponto em que o trabalho está.

## O projeto

Aplicação web para uma barbearia de uma só pessoa/espaço (Cíntia Silva): website público, marcações online e backoffice.
O motivo de existir: a barbeira usa o buk.pt e recebe muitas **marcações falsas**. Aqui, cada marcação online fica pendente até o cliente confirmar um **código de 6 dígitos por SMS** (e/ou email). Sem código, a hora é libertada.

## Stack

- Rails 8.1, Ruby 3.3.14, PostgreSQL 17 (restrição de exclusão com `btree_gist`: impede duas marcações sobrepostas para o mesmo barbeiro).
- Propshaft, importmap, Turbo, Stimulus, tailwindcss-rails 4, view_component 4.
- rails-i18n (pt-PT, com fallback para pt) e i18n-tasks.
- RSpec com fixtures, Capybara com Cuprite (Chromium), WebMock e SimpleCov.
- Docker Compose (serviços `db`, `web`, `css`), a correr no OrbStack do Mac.

## Arrancar e verificar

```bash
docker compose up -d --build          # ou: bin/controlo arrancar / arrancar.command
open http://localhost:6001            # backoffice em /admin (logins dos seeds no README)
docker compose exec web bin/checks    # o mesmo que o CI: rubocop, brakeman, importmap, i18n-tasks, rspec
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/models
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/system   # E2E (Chromium)
```

- `.env` (fora do git): `APP_PORT=6001`, `APP_URL=https://cintia-barbearia.joao99c.win` (túnel Cloudflare para o stakeholder ver a app de desenvolvimento) e `RUN_CHECKS=0|1|fix|watch`.
- A porta 6000 não serve, porque os browsers a bloqueiam (`ERR_UNSAFE_PORT`).
- `bin/controlo`, `instalar-controlo.command` e `tmp/controlo/` são uma ponte para uma sessão do Claude sem acesso ao Docker. No Claude Code não fazem falta; podem ser removidos se não forem usados.
- `RUN_CHECKS=watch` arranca `bin/checks-watch`, que corre specs a pedido através de `tmp/run-checks` e escreve em `log/checks.log`. Pela mesma razão, também é dispensável no Claude Code.

## Convenções (importantes)

- **Toda a interface é ViewComponent** (`app/components/{ui,website,widget,admin}`).
  - Os templates inline usam o heredoc **com aspas**: `erb_template <<~'ERB'`. Sem aspas, o Ruby interpola `#{}` e rebenta (já aconteceu, com um `NameError` no `TeamComponent`).
  - Componentes com bloco escrevem-se `render(X.new(...)) { ... }`, com parênteses. Sem eles, o bloco liga-se ao `.new` e perde-se (já aconteceu: os botões mostravam o `href` em vez do texto).
- **Nenhum texto hardcoded.** Tudo vai para i18n:
  - Ficheiros: `config/locales/pt-PT.yml`, `website.pt-PT.yml`, `widget.pt-PT.yml`, `admin.pt-PT.yml` e `messages.pt-PT.yml`.
  - Datas e horas usam `l()` e os formatos do rails-i18n.
  - `ApplicationComponent#translate` resolve chaves relativas (`.title`) no âmbito do componente.
  - `raise_on_missing_translations` está ligado em dev e test, e o CI corre `i18n-tasks missing`.
- **Design tokens** num só sítio: `app/assets/tailwind/theme.css`, partilhado pelo site, pelo widget e pelo backoffice.
- **Lógica de negócio em `app/services`**, organizada por padrões GoF (lista completa no README):
  - `availability/` (cálculo de horas livres);
  - `bookings/reserve`, `bookings/transition` (máquina de estados);
  - `verification/issue|check` (códigos);
  - `messaging/` (SMS: adaptadores log, twilio e test);
  - `calendars/` (Google Calendar, com `NullGateway`);
  - `subscribers/` (observers).
- Horário de funcionamento agrupado ("terça – sábado 9h até às 21h / domingo e segunda: fechado") via `OpeningHours#grouped` e `OpeningHoursHelper`.
- **Desempenho:**
  - `strict_loading` em `Service#staff_for_availability`;
  - cache de fragmentos no site (chaves em `WebsiteHelper`);
  - imagens WebP responsivas (`responsive_image_tag`);
  - fonte Archivo servida localmente.
  - Há um spec que limita as queries da página das horas: no máximo 12.
- **Commits:** autor "João Carvalho <joao99c@icloud.com>", mensagens em português. Repositório: https://github.com/joao99c/cintia-barbearia. O CI (GitHub Actions) tem três trabalhos: lint/segurança, specs e E2E.

## Testes

A estratégia está em `docs/testes.md`.

- **Base:**
  - `spec/rails_helper.rb` força `RAILS_ENV=test` e `SMS_PROVIDER=test`.
  - O relógio está fixo em terça, 1/12/2026 às 09:00 (Lisboa), em `spec/support/clock.rb`; para usar a hora real, marcar o exemplo com `real_time: true`.
  - Fixtures em `spec/fixtures`: Cíntia (dona), Rui (colaborador), serviços, horários, clientes e marcações.
  - Helpers em `spec/support`: `book`, `reserve_online`, `last_sms_code`, `count_queries`.
- **Specs escritos:**
  - modelos: `booking`, `phone_number`;
  - serviços: `availability`, `reserve`, `transition`, `verification`;
  - job: lembretes;
  - pedidos: o widget;
  - E2E: marcação no telemóvel com um código errado e depois o certo.
- **⚠️ Os specs ainda nunca correram.** Foram escritos sem conseguir executá-los. É de esperar algumas falhas na primeira execução, por exemplo:
  - o limite de queries;
  - seletores do E2E;
  - o Cuprite/Chromium dentro do Docker (a imagem tem de ser reconstruída para incluir o Chromium);
  - matchers de email ou jobs.
  Corrigir os specs (ou o código, se o spec apanhar um bug real) até ficar tudo verde.

## Estado e próximos passos

1. `docker compose up -d --build` (imagem nova com o Chromium; o `bundle install` atualiza o `Gemfile.lock`).
2. Correr `bin/checks` dentro do contentor e pôr tudo verde. Fazer commit do `Gemfile.lock` e das correções, depois push, e confirmar os três trabalhos do CI no GitHub Actions. O Brakeman tem um falso positivo ignorado em `config/brakeman.ignore`; o primeiro CI confirma que está bem.
3. Os commits locais mais recentes (testes RSpec, controlo do Docker, este ficheiro) podem ainda não estar no GitHub.
4. Testes em falta, segundo `docs/testes.md`:
   - E2E: o cliente cancela; o barbeiro marca como concluída; marcação ao balcão;
   - specs de componentes, mailers e permissões do backoffice;
   - adaptadores (Twilio, Google) com WebMock.
5. Antes de abrir ao público:
   - fornecedor de SMS real;
   - Google OAuth em produção;
   - textos legais: RGPD, política de privacidade, livro de reclamações (o João trabalha a recibos verdes, sem empresa constituída);
   - alojamento e domínio.
   A checklist completa está no Claude Doc "Lançamento": https://claude.ai/artifact/LCkV1pu2CWxNcLFtQcroZz
