module Ui
  class PageHeaderComponent < ApplicationComponent
    renders_one :actions

    erb_template <<~'ERB'
      <div class="mb-6 flex flex-wrap items-end justify-between gap-4">
        <div class="min-w-0">
          <% if @back %>
            <%= link_to t(".back", label: @back[:label]), @back[:href], class: "mb-2 inline-block text-sm text-mute no-underline hover:text-ink" %>
          <% end %>
          <h1 class="text-3xl font-extrabold tracking-tight sm:text-4xl"><%= @title %></h1>
          <% if @subtitle %><p class="mt-1 text-mute"><%= @subtitle %></p><% end %>
        </div>
        <% if actions? %><div class="flex flex-wrap gap-2"><%= actions %></div><% end %>
      </div>
    ERB

    def initialize(title:, subtitle: nil, back: nil)
      @title = title
      @subtitle = subtitle
      @back = back
    end
  end
end
