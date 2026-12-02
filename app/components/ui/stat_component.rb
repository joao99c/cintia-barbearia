module Ui
  class StatComponent < ApplicationComponent
    erb_template <<~'ERB'
      <div class="rounded-card border border-line bg-paper p-4 shadow-card">
        <p class="text-sm text-mute"><%= @label %></p>
        <p class="mt-1 text-3xl font-extrabold tracking-tight [font-variant-numeric:tabular-nums]"><%= @value %></p>
        <% if @hint %><p class="mt-1 text-xs text-mute"><%= @hint %></p><% end %>
      </div>
    ERB

    def initialize(label:, value:, hint: nil)
      @label = label
      @value = value
      @hint = hint
    end
  end
end
