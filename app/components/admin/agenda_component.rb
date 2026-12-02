# Agenda de um dia: uma coluna por colaborador no computador, empilhadas no telemóvel.
module Admin
  class AgendaComponent < ApplicationComponent
    erb_template <<~'ERB'
      <div class="grid gap-4 md:grid-cols-[repeat(auto-fit,minmax(280px,1fr))]">
        <% @staff.each do |member| %>
          <section class="rounded-card border border-line bg-paper shadow-card">
            <header class="flex items-center gap-3 border-b border-line px-4 py-3">
              <%= render Ui::AvatarComponent.new(name: member.name, color: member.color, size: :sm) %>
              <div class="min-w-0 flex-1">
                <p class="truncate font-semibold"><%= member.name %></p>
                <p class="text-xs text-mute"><%= t(".bookings_count", count: bookings_for(member).size) %></p>
              </div>
            </header>
            <% time_offs_for(member).each do |time_off| %>
              <p class="mx-4 mt-3 rounded-control bg-warning-soft px-3 py-2 text-sm text-warning">
                <%= time_off.note.present? ? t(".time_off_with_note", kind: t("enums.time_off_kind.#{time_off.kind}"), note: time_off.note) : t("enums.time_off_kind.#{time_off.kind}") %>
              </p>
            <% end %>
            <% if bookings_for(member).any? %>
              <ul class="divide-y divide-line">
                <% bookings_for(member).each do |booking| %>
                  <%= render Admin::BookingRowComponent.new(booking: booking, show_staff: false) %>
                <% end %>
              </ul>
            <% else %>
              <p class="px-4 py-8 text-center text-sm text-mute"><%= t(".empty") %></p>
            <% end %>
          </section>
        <% end %>
      </div>
    ERB

    def initialize(staff:, bookings_by_user:, time_offs_by_user:)
      @staff = staff
      @bookings_by_user = bookings_by_user
      @time_offs_by_user = time_offs_by_user
    end

    private

    def bookings_for(member) = @bookings_by_user.fetch(member.id, [])

    def time_offs_for(member) = @time_offs_by_user.fetch(member.id, []) + @time_offs_by_user.fetch(nil, [])
  end
end
