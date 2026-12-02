# Tabela de serviços e preços, lida da base de dados. Cada linha abre a marcação
# já com esse serviço escolhido.
module Website
  class ServicesComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="servicos" class="px-[max(5vw,18px)] py-16 sm:py-24">
        <div class="mx-auto max-w-6xl">
          <div class="mb-10 flex flex-wrap items-end justify-between gap-6">
            <div>
              <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight">Serviços e preços</h2>
              <p class="mt-3 max-w-[56ch] text-lg text-mute">Preços claros, sem surpresas no fim. Toca num serviço para marcar.</p>
            </div>
            <%= render Website::BookButtonComponent.new(label: "Escolher serviço") %>
          </div>
          <div class="grid gap-x-16 md:grid-cols-2">
            <% columns.each do |column| %>
              <div>
                <% column.each do |category| %>
                  <h3 class="mt-8 border-b border-ink pb-2.5 text-sm font-semibold text-mute"><%= category.name %></h3>
                  <ul>
                    <% category.services.select(&:active).each do |service| %>
                      <li class="border-b border-line">
                        <a href="<%= widget_start_path(service_id: service.id) %>" data-action="booking-modal#open" data-booking-modal-service-id-param="<%= service.id %>"
                           class="group grid grid-cols-[minmax(0,auto)_minmax(16px,1fr)_auto] items-baseline gap-3 py-4 no-underline">
                          <span>
                            <span class="font-semibold group-hover:underline"><%= service.name %></span>
                            <span class="block text-sm text-mute"><%= helpers.format_duration(service.duration_minutes) %></span>
                          </span>
                          <i class="-translate-y-1 border-b border-dotted border-mute/50"></i>
                          <span class="text-xl font-bold whitespace-nowrap [font-stretch:118%] [font-variant-numeric:tabular-nums]"><%= helpers.format_price(service.price_cents) %></span>
                        </a>
                      </li>
                    <% end %>
                  </ul>
                <% end %>
              </div>
            <% end %>
          </div>
        </div>
      </section>
    ERB

    def initialize(categories:)
      @categories = categories.to_a
    end

    private

    # Duas colunas equilibradas pelo número de serviços.
    def columns
      left, right = [], []
      @categories.each do |category|
        (count(left) <= count(right) ? left : right) << category
      end
      [ left, right ]
    end

    def count(column) = column.sum { |category| category.services.count(&:active) }
  end
end
