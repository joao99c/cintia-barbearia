# Moldura de cada passo do widget: turbo-frame, indicador de passos, título e avisos.
module Widget
  class FrameComponent < ApplicationComponent
    STEPS = [ "Serviço", "Dia e hora", "Os seus dados", "Confirmar" ].freeze

    renders_one :back

    erb_template <<~'ERB'
      <%= helpers.turbo_frame_tag "booking" do %>
        <div class="space-y-5">
          <% if @step %>
            <ol class="grid grid-cols-4 gap-1.5" aria-label="Passos">
              <% STEPS.each_with_index do |label, index| %>
                <li class="space-y-1.5">
                  <span class="<%= cx("block h-1 rounded-full", index < @step ? "bg-ink" : "bg-line") %>"></span>
                  <span class="<%= cx("hidden text-[11px] sm:block", index + 1 == @step ? "font-semibold" : "text-mute") %>"><%= label %></span>
                </li>
              <% end %>
            </ol>
          <% end %>
          <div>
            <% if back? %><div class="mb-2"><%= back %></div><% end %>
            <h2 class="text-2xl font-extrabold tracking-tight"><%= @title %></h2>
            <% if @subtitle %><p class="mt-1 text-mute"><%= @subtitle %></p><% end %>
          </div>
          <% @messages.each do |type, message| %>
            <p role="alert" class="<%= cx("rounded-control px-4 py-3 text-sm", type == "alert" ? "bg-danger-soft text-danger" : "bg-success-soft text-success") %>"><%= message %></p>
          <% end %>
          <%= content %>
        </div>
      <% end %>
    ERB

    def initialize(title:, step: nil, subtitle: nil, flash: {})
      @title = title
      @step = step
      @subtitle = subtitle
      @messages = flash.to_hash.slice("notice", "alert").compact_blank
    end
  end
end
