# Estratégia de testes

**Decisões:** RSpec · fixtures · E2E com Capybara (system specs). Tudo dentro do projeto Rails, a correr no mesmo `bundle exec rspec`.

Pirâmide: muitos testes rápidos onde está o risco (horas livres, sobreposições, códigos SMS, permissões) e poucos testes num browser real, só para os percursos que não podem falhar.

## Tipos de spec

| Pasta | Tipo | O que testa nesta app | Quantos |
|---|---|---|---|
| `spec/models` | model | Validações, máquina de estados da marcação (`Booking::TRANSITIONS`), scopes (`occupying`, `on_day`), `PhoneNumber`, `WeeklySchedule`, `OpeningHours#grouped` | 30–40 |
| `spec/services` | (sem tipo) | `Availability::Calculator` / `Query` / `OpenDays`, `Bookings::Reserve` / `Transition`, `Verification::Issue` / `Check`, `BookingEvents` e subscritores | 30–40 |
| `spec/helpers` | helper | `day_label`, `format_duration`, `opening_days_label`, `responsive_image_tag` | ~8 |
| `spec/components` | component | `Widget::SlotPickerComponent`, `Admin::BookingRowComponent` (botões por estado), `Admin::ShellComponent` (gestão vs barbeiro), secções do site | ~15 |
| `spec/requests` | request | Fluxo do widget pedido a pedido, login e permissões, `rate_limit`, link de cancelamento, `.ics`, CRUD da gestão, número de queries da página das horas | 20–30 |
| `spec/mailers` | mailer | Assunto, conteúdo e links de `BookingMailer` e `PasswordsMailer` | ~6 |
| `spec/jobs` | job | `BookingReminderJob` sem duplicados, `BookingMessageJob`, `CalendarSyncJob` com gateway falso | ~6 |
| `spec/services/messaging`, `spec/services/calendars` | (sem tipo) | Adaptadores externos (Twilio, Intel Tele, Google): formato dos pedidos e erros, com WebMock | ~8 |
| `spec/system` | system | **E2E** num Chrome real (Capybara + Cuprite), ver abaixo | 4–5 |

Os controladores testam-se por request specs, não por controller specs (recomendação atual do RSpec e do Rails).

## E2E (system specs com Capybara)

- **Driver:** Cuprite (Chrome headless via CDP, sem chromedriver). No Docker de desenvolvimento, o Chromium é instalado na imagem; no GitHub Actions, usa o Chrome que já vem nos runners.
- **Percursos:**
  1. Cliente abre o site no telemóvel (390×844), carrega em "Marcar o meu corte", escolhe serviço, pessoa, dia e hora, preenche os dados, recebe o código e vê "Está marcado!".
  2. Código errado mostra o aviso; o código certo confirma.
  3. Cliente abre o link da confirmação e cancela; a hora volta a ficar livre.
  4. Barbeiro entra na gestão (desktop), vê a marcação na agenda e marca "Concluída".
  5. Gestão cria uma marcação ao balcão para outro colaborador.
- Os percursos de cliente correm em viewport de telemóvel; os da gestão em desktop.

## Dados de teste: fixtures

- `spec/fixtures/*.yml` com o "mundo base", carregado em todos os specs (`config.global_fixtures = :all`):
  - a barbearia (`businesses`), `cintia` (gestão) e `colaborador` (barbeiro);
  - duas categorias e quatro serviços com durações conhecidas;
  - horário semanal de terça a sábado, 9h–21h.
- Marcações em fixtures só para estados fixos (uma confirmada, uma pendente com reserva temporária, uma cancelada). As marcações que cada spec precisa são criadas com auxiliares em `spec/support/booking_helpers.rb` (ex.: `book(:corte, at: "2026-12-05 10:00", with: users(:cintia))`).
- `use_transactional_fixtures = true`, também nos system specs (o servidor do Capybara partilha a ligação à base de dados).
- Ligações ao Google ficam fora das fixtures (tokens cifrados): os specs que precisam delas criam-nas.

## Regras

- **Sem rede:** `WebMock.disable_net_connect!(allow_localhost: true)` (o localhost fica para o Capybara e o Chrome).
- **SMS falso:** `SMS_PROVIDER=test` usa um fornecedor que guarda as mensagens numa lista (`Messaging::SmsProviders::Test.deliveries`), como o `ActionMailer` faz com os emails. Os specs leem dali o código enviado.
- **Tempo controlado:** `travel_to` em tudo o que depende da hora (`ActiveSupport::Testing::TimeHelpers`), com casos para a mudança de hora (último domingo de março e de outubro) e para o fuso de Lisboa.
- **PostgreSQL real:** a restrição que impede marcações sobrepostas vive na base de dados e testa-se lá (`ActiveRecord::ExclusionViolation`).
- **Número de queries:** `assert_queries_count` na página das horas, para a otimização (18 → 11 queries) não regredir.
- **Bug corrigido = spec primeiro:** reproduzir o bug num spec que falha, depois corrigir. Funcionalidades novas: specs primeiro na lógica de negócio.
- **Descrições em português:** `it "não deixa marcar duas vezes a mesma hora"`.
- **Cobertura:** relatório SimpleCov em `coverage/`. Indicador, não barreira: objetivo acima de 90 % em `app/services` e `app/models`.

## Fora dos testes automáticos

- SMS e Google verdadeiros: testes manuais no servidor de produção (lista de lançamento, secção 5).
- Regressão visual: quando o design estiver aprovado.
- Testes de carga: não se justificam com dois colaboradores.

## Gems

`rspec-rails`, `capybara`, `cuprite`, `webmock`, `simplecov` (grupo `test`; `rspec-rails` também em `development` para os geradores).

## Comandos

```bash
docker compose exec web bundle exec rspec                       # tudo
docker compose exec web bundle exec rspec spec/services         # uma pasta
docker compose exec web bundle exec rspec --exclude-pattern "spec/system/**/*_spec.rb"   # sem browser
docker compose exec web bin/checks                              # o mesmo que o CI
```

## CI

- Trabalho **Testes**: todos os specs exceto `spec/system`, mais `i18n-tasks missing`.
- Trabalho **E2E**: `spec/system` com Chrome (acrescenta 1–2 minutos por push). Em caso de falha, guarda as capturas de ecrã de `tmp/capybara` como artefacto.
- Os testes Minitest atuais (`test/`) passam para `spec/` e a pasta `test/` desaparece.
