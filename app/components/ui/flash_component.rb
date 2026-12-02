module Ui
  class FlashComponent < ApplicationComponent
    TONES = { "notice" => "bg-ink text-paper", "alert" => "bg-danger text-paper" }.freeze

    erb_template <<~'ERB'
      <div class="pointer-events-none fixed inset-x-0 top-3 z-50 flex flex-col items-center gap-2 px-4" aria-live="polite">
        <% @messages.each do |type, message| %>
          <div data-controller="dismiss" data-dismiss-after-value="5000"
               class="<%= cx("pointer-events-auto flex max-w-md items-start gap-3 rounded-control px-4 py-3 text-sm shadow-float", TONES.fetch(type.to_s, TONES["notice"])) %>">
            <span class="flex-1"><%= message %></span>
            <button type="button" data-action="dismiss#close" class="opacity-70 hover:opacity-100" aria-label="<%= t(".close") %>">✕</button>
          </div>
        <% end %>
      </div>
    ERB

    def initialize(flash:)
      @messages = flash.to_hash.slice("notice", "alert").compact_blank
    end

    def render? = @messages.any?
  end
end
