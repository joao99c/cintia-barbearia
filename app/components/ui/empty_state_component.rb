module Ui
  class EmptyStateComponent < ApplicationComponent
    renders_one :action

    erb_template <<~'ERB'
      <div class="rounded-card border border-dashed border-line px-6 py-10 text-center">
        <p class="font-semibold"><%= @title %></p>
        <% if @body %><p class="mx-auto mt-1 max-w-sm text-sm text-mute"><%= @body %></p><% end %>
        <% if action? %><div class="mt-4"><%= action %></div><% end %>
      </div>
    ERB

    def initialize(title:, body: nil)
      @title = title
      @body = body
    end
  end
end
