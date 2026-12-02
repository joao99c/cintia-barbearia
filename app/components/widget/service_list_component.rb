# Passo 1: lista de serviços agrupados por categoria.
module Widget
  class ServiceListComponent < ApplicationComponent
    erb_template <<~'ERB'
      <div class="space-y-6">
        <% @categories.each do |category| %>
          <section>
            <h3 class="mb-2 text-sm font-semibold text-mute"><%= category.name %></h3>
            <ul class="divide-y divide-line overflow-hidden rounded-control border border-line">
              <% category.services.select(&:active).each do |service| %>
                <li>
                  <%= link_to widget_slots_path(service_id: service.id),
                        class: "flex items-center gap-4 px-4 py-3.5 no-underline transition-colors hover:bg-stone" do %>
                    <span class="min-w-0 flex-1">
                      <span class="block font-semibold"><%= service.name %></span>
                      <span class="block text-sm text-mute"><%= helpers.format_duration(service.duration_minutes) %></span>
                    </span>
                    <span class="font-bold whitespace-nowrap"><%= helpers.format_price(service.price_cents) %></span>
                    <%= render Ui::IconComponent.new(:chevron_right, size: 18, class: "text-mute") %>
                  <% end %>
                </li>
              <% end %>
            </ul>
          </section>
        <% end %>
      </div>
    ERB

    def initialize(categories:)
      @categories = categories
    end
  end
end
