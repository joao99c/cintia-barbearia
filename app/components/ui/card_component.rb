module Ui
  class CardComponent < ApplicationComponent
    renders_one :actions

    erb_template <<~'ERB'
      <section class="<%= cx("rounded-card border border-line bg-paper shadow-card", @class) %>">
        <% if @title || actions? %>
          <header class="flex flex-wrap items-center justify-between gap-3 border-b border-line px-5 py-4">
            <div>
              <h2 class="text-lg font-bold"><%= @title %></h2>
              <% if @subtitle %><p class="text-sm text-mute"><%= @subtitle %></p><% end %>
            </div>
            <%= actions %>
          </header>
        <% end %>
        <div class="<%= cx("p-5" => @padded) %>"><%= content %></div>
      </section>
    ERB

    def initialize(title: nil, subtitle: nil, padded: true, class: nil)
      @title = title
      @subtitle = subtitle
      @padded = padded
      @class = binding.local_variable_get(:class)
    end
  end
end
