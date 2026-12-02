# Navegação entre dias (‹ hoje ›) com seletor de data.
module Admin
  class DateNavComponent < ApplicationComponent
    erb_template <<~'ERB'
      <div class="mb-5 flex flex-wrap items-center gap-2">
        <%= link_to @url_for.call(@date - 1), class: arrow_class, aria: { label: t(".previous") } do %><%= render Ui::IconComponent.new(:chevron_left) %><% end %>
        <p class="min-w-44 text-center font-semibold"><%= helpers.day_label(@date) %></p>
        <%= link_to @url_for.call(@date + 1), class: arrow_class, aria: { label: t(".next") } do %><%= render Ui::IconComponent.new(:chevron_right) %><% end %>
        <%= form_with url: @url_for.call(nil), method: :get, data: { controller: "auto-submit" }, class: "ml-auto" do %>
          <input type="date" name="date" value="<%= @date.iso8601 %>" data-action="change->auto-submit#submit"
                 class="rounded-control border border-line bg-paper px-3 py-2 text-base" aria-label="<%= t(".pick") %>">
        <% end %>
      </div>
    ERB

    def initialize(date:, url_for:)
      @date = date
      @url_for = url_for
    end

    private

    def arrow_class = "grid size-11 place-items-center rounded-full border border-line bg-paper hover:border-ink"
  end
end
