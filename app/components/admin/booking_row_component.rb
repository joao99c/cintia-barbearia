# Uma marcação numa lista: hora, cliente, serviço, colaborador, estado e ações rápidas.
module Admin
  class BookingRowComponent < ApplicationComponent
    QUICK_ACTIONS = %w[confirmed completed no_show].freeze

    erb_template <<~'ERB'
      <li class="flex flex-wrap items-center gap-x-4 gap-y-2 px-4 py-3 sm:flex-nowrap">
        <div class="w-16 shrink-0">
          <p class="text-lg font-bold [font-variant-numeric:tabular-nums]"><%= helpers.time_label(@booking.starts_at) %></p>
          <% if @show_date %><p class="text-xs text-mute"><%= l(@booking.starts_at.to_date, format: :short) %></p><% end %>
        </div>
        <%= link_to admin_booking_path(@booking), class: "min-w-0 flex-1 no-underline" do %>
          <p class="truncate font-semibold"><%= @booking.client.name %></p>
          <p class="truncate text-sm text-mute">
            <%= [ @booking.service.name, helpers.format_duration(@booking.duration_minutes), (@booking.user.first_name if @show_staff) ].compact.join(" · ") %>
          </p>
        <% end %>
        <div class="flex items-center gap-2">
          <%= render(Ui::BadgeComponent.new(tone: helpers.booking_status_tone(@booking.status))) { @booking.status_label } %>
          <% quick_actions.each do |status| %>
            <%= button_to t(".actions.#{status}"), transition_admin_booking_path(@booking, to: status), method: :patch,
                  class: "rounded-full border border-line px-3 py-1 text-xs font-semibold hover:border-ink" %>
          <% end %>
        </div>
      </li>
    ERB

    def initialize(booking:, show_staff: true, show_date: false)
      @booking = booking
      @show_staff = show_staff
      @show_date = show_date
    end

    private

    def quick_actions
      QUICK_ACTIONS.select { |status| @booking.can_transition_to?(status) }
    end
  end
end
