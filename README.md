# Cíntia Silva Barbearia — protótipo v0.1

Aplicação Ruby on Rails feita à medida para **uma única barbearia**:

- **Website público** (`/`) com serviços e preços lidos da base de dados.
- **Widget de marcação** em Stimulus, sem login. Abre numa janela no próprio site, ou em `/marcar`. O cliente confirma a marcação com um código por SMS e/ou email.
- **Backoffice** (`/admin`) para a equipa: agenda, marcações, clientes, serviços, colaboradores, horários, férias e definições.
- **Google Calendar** por colaborador:
  - as marcações aparecem no calendário pessoal;
  - os compromissos pessoais bloqueiam horas no site.

> **Estado:** protótipo escrito sem acesso a Rails no ambiente onde foi criado.
> - Toda a sintaxe Ruby e ERB foi verificada.
> - O cálculo de disponibilidade e a normalização de telemóveis têm testes que passam.
> - A app em si ainda não arrancou. Espere pequenos ajustes no primeiro `docker compose up`.

---

## Arrancar (Docker)

```bash
docker compose up --build
```

| O quê | Onde |
|---|---|
| Website | http://localhost:6001 |
| Marcação direta | http://localhost:6001/marcar |
| Backoffice | http://localhost:6001/admin |
| Login (seeds) | `cintia@example.com` / `barbearia2026` (gestão) · `colaborador@example.com` / `barbearia2026` |

Em desenvolvimento:
- **SMS:** não são enviados. O texto (com o código) aparece no log do contentor `web`.
- **Emails:** ficam em `tmp/mails/`.

Comandos úteis:

```bash
docker compose exec web bin/rails db:seed      # repor dados iniciais (idempotente)
docker compose exec web bin/rails console
docker compose exec web bundle exec rspec
```

O primeiro `bundle install` gera o `Gemfile.lock`. Faça commit dele.

### Testes

RSpec, fixtures e E2E com Capybara: estratégia completa em [`docs/testes.md`](docs/testes.md).

```bash
docker compose exec web bundle exec rspec              # tudo (o E2E usa o Chromium da imagem)
docker compose exec web bundle exec rspec spec/system  # só E2E
```

Sem abrir um terminal no contentor: com `RUN_CHECKS=watch` no `.env`, `echo spec/services > tmp/run-checks` corre esses specs e escreve o resultado em `log/checks.log` (ver `bin/checks-watch`).

### Verificações e CI

- `docker compose exec web bin/checks`: RuboCop, Brakeman, `importmap audit`, chaves i18n em falta e RSpec, os mesmos passos do GitHub Actions (`.github/workflows/ci.yml`). `bin/checks --fix` corrige primeiro o estilo.
- Com `RUN_CHECKS=1` (ou `fix`) no `.env`, as verificações correm no arranque do Docker e o resultado fica no log.

### Desempenho

- **Fotografias:** cada foto do site existe em `app/assets/images/website/<nome>-{480,800,1100}.webp`, já em preto e branco. O helper `responsive_image_tag "website/<nome>"` gera o `srcset`. Para trocar uma foto, gere as três larguras com o mesmo nome.
- **Fonte:** a Archivo é servida pelo próprio site (`app/assets/fonts`), com `preload`.
- **Cache:** serviços, equipa, horário e rodapé do site ficam em cache. As chaves mudam sozinhas quando os dados, os componentes ou os textos mudam (`WebsiteHelper`). Em desenvolvimento, a cache de fragmentos liga-se e desliga-se com `bin/rails dev:cache`.
- **Google Calendar:** um pedido por janela de 21 dias (em cache 2 minutos), com 3 s de ligação e 5 s de leitura no máximo; se o Google falhar, a agenda continua com os dados da app.

### Mostrar a app pelo túnel Cloudflare

1. Crie um ficheiro `.env` na raiz (não vai para o git):
   ```
   APP_PORT=6001
   APP_URL=https://barbearia.o-seu-dominio.pt
   ```
2. No Cloudflare Zero Trust, aponte o hostname público do túnel para `http://localhost:6001`.
3. Proteja o hostname com uma regra do **Cloudflare Access** (por exemplo, código por email só para os emails autorizados). A app de desenvolvimento usa as palavras-passe dos seeds e mostra erros detalhados, por isso não deve ficar aberta a qualquer pessoa.
4. `docker compose up` (ou `arrancar.command`).

A porta 6000 não serve: o Chrome e o Firefox bloqueiam-na (`ERR_UNSAFE_PORT`).

### Arrancar, parar e controlo à distância (Mac)

- `arrancar.command` arranca a app em segundo plano e mostra o registo; fechar a janela não pára a app. `parar.command` pára-a.
- `bin/controlo arrancar|parar|reiniciar|reconstruir|estado` faz o mesmo no terminal. As ações ficam em `log/controlo.log` e o registo da app em `log/arranque.log`.
- `instalar-controlo.command` (uma vez) instala um agente do launchd que executa pedidos escritos em `tmp/controlo/`: um ficheiro com o nome de um destes comandos. Serve para o Claude (ou outra ferramenta sem acesso ao Docker) reiniciar a app. Só os cinco comandos são aceites e o conteúdo dos ficheiros nunca é executado. Remove-se com `desinstalar-controlo.command`.

---

## Arquitetura

```
app/
  assets/tailwind/
    theme.css            ← DESIGN TOKENS partilhados (site + widget + backoffice)
    application.css      ← entrada única do Tailwind 4
  components/            ← TODA a interface é ViewComponent
    ui/                  ← peças genéricas: Button, Card, Badge, Field, Icon, Flash…
    website/             ← secções do site: Hero, Services, Team, Visit, FAQ, Footer…
    widget/              ← passos da marcação: Frame, ServiceList, SlotPicker, Summary, Modal
    admin/               ← Shell (menus), Agenda, BookingRow, DateNav
  controllers/
    website_controller.rb
    widget/              ← fluxo público de marcação (turbo-frame "booking")
    admin/               ← backoffice
  services/              ← lógica de negócio, separada dos controladores
    availability/        ← cálculo de horários livres
    bookings/            ← Reserve, Transition
    verification/        ← Issue, Check (códigos SMS/email)
    messaging/           ← Notifier + fornecedores de SMS
    calendars/           ← Google Calendar
    subscribers/         ← reações a eventos das marcações
  form_builders/         ← TailwindFormBuilder: todos os formulários com o mesmo aspeto
  javascript/controllers ← Stimulus: booking-modal, otp, menu, dismiss, auto-submit…
```

### Padrões de desenho (Gang of Four) e onde estão

| Padrão | Onde | Para quê |
|---|---|---|
| **Command** | `ApplicationCommand`, `Bookings::Reserve`, `Bookings::Transition`, `Verification::Issue/Check` | Cada caso de uso numa classe com `.call` e um `Result` |
| **State** | `Booking::TRANSITIONS` + `transition_to!` | Ciclo de vida da marcação sem `if`s espalhados |
| **Observer** | `BookingEvents` + `Subscribers::*` | Confirmar/cancelar avisa o cliente e o Google sem acoplar código |
| **Strategy + Factory Method** | `Messaging::SmsProviders.build` | Trocar de fornecedor de SMS pela variável `SMS_PROVIDER` |
| **Adapter** | `Calendars::GoogleGateway`, `SmsProviders::Twilio` | APIs externas atrás de uma interface simples |
| **Null Object** | `Calendars::NullGateway` | Colaborador sem Google ligado (o código nunca pergunta "está ligado?") |
| **Composite** | `Availability::BusySources::Composite` | Marcações, férias e Google somados como uma só fonte de "ocupado" |
| **Template Method** | `SmsProviders::Base#deliver` → `#transmit` | Validação e registo comuns, envio específico de cada fornecedor |
| **Facade** | `Messaging::Notifier` | Um único sítio para "avisar o cliente" (SMS e email) |
| **Singleton** | `Business.current` | Empresa única (preparado para multi-empresa no futuro) |

Outras decisões:

- **Marcações sobrepostas são impossíveis na base de dados.** Uma restrição de exclusão PostgreSQL (`bookings_no_overlap`) impede que o mesmo colaborador tenha duas marcações ativas sobrepostas, mesmo com pedidos simultâneos.
- **Reserva temporária:** a hora fica guardada durante `hold_minutes` enquanto o cliente confirma o código. Se não confirmar, expira.
- **Códigos:**
  - guardados só como HMAC;
  - validade de 10 minutos e máximo de 5 tentativas;
  - máximo de 5 códigos por número por hora;
  - `rate_limit` nos controladores.
- **Núcleo de disponibilidade em Ruby puro** (`Availability::Calculator`): testável sem Rails nem base de dados.

---

## Textos e traduções (i18n)

Nenhum texto visível está escrito no código: está tudo em `config/locales/`.

| Ficheiro | O quê |
|---|---|
| `pt-PT.yml` | Base: formatos de data e moeda, modelos, estados, horário, mensagens de validação próprias |
| `website.pt-PT.yml` | Secções do site (`website.hero_component.*`, …) |
| `widget.pt-PT.yml` | Passos da marcação online |
| `admin.pt-PT.yml` | Backoffice e componentes de UI |
| `messages.pt-PT.yml` | SMS, emails, erros dos casos de uso, login e avisos |

- Os textos genéricos do Rails (validações, números, "há 3 dias") vêm da gem **rails-i18n**. A app usa `pt-PT` com fallback para o `pt` da gem: o que quisermos diferente sobrepõe-se no nosso ficheiro.
- Nas views usa-se *lazy lookup* (`t(".title")` em `admin/services/index` → `admin.services.index.title`).
- Nos componentes, `t(".title")` procura no âmbito do componente (`Website::HeroComponent` → `website.hero_component.title`).
- Em desenvolvimento e nos testes, uma tradução em falta dá erro (`raise_on_missing_translations`).
- `docker compose exec web bundle exec i18n-tasks health` lista chaves em falta ou sem uso.
- Para acrescentar inglês: copiar os ficheiros para `*.en.yml`, traduzir e juntar `:en` a `available_locales`.

---

## Mudar o design

Ainda não existe aprovação do design. Para o mudar, há três níveis, do mais simples ao mais profundo:

1. **Cores, letra, cantos e sombras:** `app/assets/tailwind/theme.css`. Muda o site, o widget e o backoffice ao mesmo tempo.
2. **Botões, campos, cartões e avisos:** `app/components/ui/*` e `app/form_builders/tailwind_form_builder.rb`. As variantes estão em constantes no topo de cada componente.
3. **Estrutura do site:** cada secção é um componente em `app/components/website/`. A ordem está em `app/views/website/show.html.erb`.

---

## Funcionalidades incluídas (v0.1)

**Website e widget**
- Serviços e preços da base de dados. Tocar num serviço abre a marcação já com esse serviço.
- Passos da marcação: serviço → colaborador (ou "qualquer pessoa") → dia → hora → dados → código → confirmação.
- "Qualquer pessoa" distribui as marcações pelo colaborador com menos trabalho nesse dia.
- Página da marcação para o cliente: ver, adicionar ao calendário (.ics) e cancelar até X horas antes.
- Código por SMS, email ou ambos. Preenchimento automático no iPhone e no Android (`one-time-code`).

**Backoffice** (responsivo: separadores em baixo no telemóvel, barra lateral no computador)
- Início com o dia de hoje, receita prevista e próxima marcação.
- Agenda diária por colaborador.
- Marcações:
  - lista com filtros;
  - criação manual (ao balcão ou por telefone);
  - confirmar, concluir, marcar falta e cancelar.
- Clientes: histórico, faltas, notas internas e **bloquear número**.
- Serviços e categorias: CRUD, quem faz cada serviço, esconder sem apagar.
- Equipa:
  - adicionar colaboradores (recebem convite por email);
  - funções (gestão / barbeiro), cor na agenda, desativar;
  - horário semanal com pausas;
  - férias, doença, folgas e encerramento de toda a barbearia.
- Definições:
  - dados da barbearia;
  - intervalo entre horários, antecedência mínima, dias de antecedência máxima, prazo de cancelamento e pausa entre clientes;
  - canal de verificação.
- Google Calendar por colaborador.

**Permissões**
- **Gestão:** tudo.
- **Barbeiro:** as suas marcações, o seu horário e as suas ausências.

---

## Configuração

| Variável | Para quê |
|---|---|
| `DATABASE_URL` | PostgreSQL |
| `SECRET_KEY_BASE` | Produção |
| `AR_ENCRYPTION_PRIMARY_KEY`, `AR_ENCRYPTION_DETERMINISTIC_KEY`, `AR_ENCRYPTION_KEY_DERIVATION_SALT` | Cifra dos tokens do Google (gerar com `bin/rails db:encryption:init`) |
| `SMS_PROVIDER` | `log` (desenvolvimento) ou `twilio` |
| `SMS_SENDER_NAME` | Nome do remetente (máx. 11 caracteres) |
| `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM` | Se `SMS_PROVIDER=twilio` |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | Google Calendar |
| `MAIL_FROM`, `SMTP_*`, `APP_HOST` | Email em produção |

### Google Calendar

1. Na Google Cloud Console, crie um projeto e ative a **Google Calendar API**.
2. Configure o ecrã de consentimento OAuth com os âmbitos `calendar.events`, `calendar.freebusy`, `openid` e `email`.
3. Crie credenciais **OAuth client ID** (tipo "Web application"), com o redirect URI `http://localhost:6001/admin/google-calendar/callback` (e o do túnel e o de produção).
4. Ponha o ID e o segredo no `docker-compose.yml` e reinicie.
5. Cada colaborador entra no backoffice → **Google Calendar** → **Ligar**.

### Outro fornecedor de SMS (ex.: Intel Telecom)

Crie uma classe em `app/services/messaging/sms_providers.rb` que herde de `Base` e implemente `transmit(to:, body:)`. Depois registe-a em `PROVIDERS` e use `SMS_PROVIDER=intel_tele`.

---

## Próximos passos sugeridos

1. Arrancar com Docker, corrigir o que falhar e fazer commit do `Gemfile.lock`.
2. Testes de integração (Reserve, Check, widget de ponta a ponta) e fixtures.
3. **Solid Queue** em produção (lembretes da véspera e expiração de reservas: ver `config/recurring.yml`).
4. Reagendar uma marcação (cliente e equipa) e lista de espera.
5. Fotografias da equipa e da galeria com Active Storage, em vez de `photo_path`.
6. Captcha invisível (Cloudflare Turnstile) no passo dos dados.
7. Confirmar durações e descrições dos serviços (os preços são os da BUK; as durações são estimativas).
8. Sinal ou pré-pagamento opcional (MB WAY) para serviços longos.
