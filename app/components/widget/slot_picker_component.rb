# Passo 2: colaborador, dia (faixa horizontal) e horas livres.
module Widget
  class SlotPickerComponent < ApplicationComponent
    erb_template <<~'ERB'
      <div class="space-y-5">
        <% if @staff_options.size > 1 %>
          <div>
            <p class="mb-2 text-sm font-semibold">Com quem?</p>
            <div class="flex flex-wrap gap-2">
              <%= link_to "Qualquer pessoa", url(staff_id: nil), class: chip_class(@staff.nil?) %>
              <% @staff_options.each do |member| %>
                <%= link_to member.first_name, url(staff_id: member.id), class: chip_class(@staff == member) %>
              <% end %>
            </div>
          </div>
        <% end %>

        <div>
          <p class="mb-2 text-sm font-semibold">Dia</p>
          <div class="-mx-1 flex snap-x gap-2 overflow-x-auto px-1 pb-2" data-controller="day-strip">
            <% @days.each do |day| %>
              <% selected = day.date == @date %>
              <% if day.open %>
                <%= link_to url(date: day.date.iso8601), class: day_class(selected, true), data: (selected ? { day_strip_target: "selected" } : {}) do %>
                  <span class="text-[11px] uppercase text-current/70"><%= t("date.abbr_day_names")[day.date.wday] %></span>
                  <span class="text-xl font-bold"><%= day.date.day %></span>
                  <span class="text-[11px] text-current/70"><%= t("date.abbr_month_names")[day.date.month] %></span>
                <% end %>
              <% else %>
                <span class="<%= day_class(false, false) %>" aria-disabled="true">
                  <span class="text-[11px] uppercase"><%= t("date.abbr_day_names")[day.date.wday] %></span>
                  <span class="text-xl font-bold"><%= day.date.day %></span>
                  <span class="text-[11px]">fechado</span>
                </span>
              <% end %>
            <% end %>
          </div>
        </div>

        <div>
          <p class="mb-2 text-sm font-semibold"><%= helpers.day_label(@date) %></p>
          <% if @slots.any? %>
            <div class="grid grid-cols-3 gap-2 sm:grid-cols-4">
              <% @slots.each do |slot| %>
                <%= link_to helpers.time_label(slot.starts_at),
                      widget_details_path(service_id: @service.id, staff_id: slot.user.id, starts_at: slot.starts_at.iso8601),
                      class: "rounded-control border border-line py-3 text-center font-semibold no-underline [font-variant-numeric:tabular-nums] hover:border-ink hover:bg-ink hover:text-paper" %>
              <% end %>
            </div>
          <% else %>
            <p class="rounded-control bg-stone px-4 py-6 text-center text-sm text-mute">Não há horas livres neste dia. Experimente outro dia<%= " ou outra pessoa" if @staff %>.</p>
          <% end %>
        </div>
      </div>
    ERB

    def initialize(service:, staff_options:, staff:, days:, date:, slots:)
      @service = service
      @staff_options = staff_options
      @staff = staff
      @days = days
      @date = date
      @slots = slots
    end

    private

    def url(**changes)
      params = { service_id: @service.id, staff_id: @staff&.id, date: @date.iso8601 }.merge(changes).compact
      widget_slots_path(params)
    end

    def chip_class(active)
      cx("rounded-full border px-4 py-2 text-sm font-semibold no-underline",
         active ? "border-ink bg-ink text-paper" : "border-line hover:border-ink")
    end

    def day_class(selected, open)
      cx("flex w-16 shrink-0 snap-start flex-col items-center rounded-control border py-2 no-underline",
         if selected then "border-ink bg-ink text-paper"
         elsif open then "border-line hover:border-ink"
         else "border-line bg-stone text-mute/60"
         end)
    end
  end
end
