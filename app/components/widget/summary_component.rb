# Resumo da marcação (serviço, dia/hora, com quem, preço).
module Widget
  class SummaryComponent < ApplicationComponent
    erb_template <<~'ERB'
      <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2 rounded-control bg-stone px-4 py-3 text-sm">
        <dt class="text-mute">Serviço</dt><dd class="font-semibold"><%= @service.name %></dd>
        <dt class="text-mute">Quando</dt><dd class="font-semibold"><%= helpers.day_label(local.to_date) %>, <%= local.strftime("%H:%M") %></dd>
        <dt class="text-mute">Com</dt><dd class="font-semibold"><%= @user.first_name %></dd>
        <dt class="text-mute">Preço</dt><dd class="font-semibold"><%= helpers.format_price(@price_cents || @service.price_cents) %> · <%= helpers.format_duration(@service.duration_minutes) %></dd>
      </dl>
    ERB

    def initialize(service:, user:, starts_at:, price_cents: nil)
      @service = service
      @user = user
      @starts_at = starts_at
      @price_cents = price_cents
    end

    private

    def local = @starts_at.in_time_zone(helpers.business.zone)
  end
end
