module Website
  class FaqComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="perguntas" class="px-[max(5vw,18px)] pb-16 sm:pb-24">
        <div class="mx-auto grid max-w-6xl gap-8 lg:grid-cols-[minmax(0,0.8fr)_minmax(0,1.2fr)] lg:gap-20">
          <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t(".title") %></h2>
          <div class="divide-y divide-line border-y border-line">
            <% t(".questions", hours: @business.cancellation_notice_hours, deep_interpolation: true).each do |item| %>
              <details class="group py-2">
                <summary class="flex min-h-11 cursor-pointer list-none items-center justify-between gap-4 py-2 text-lg font-semibold">
                  <%= item[:question] %>
                  <span class="text-2xl text-mute transition-transform group-open:rotate-45" aria-hidden="true">+</span>
                </summary>
                <p class="pb-3 text-mute"><%= item[:answer] %></p>
              </details>
            <% end %>
          </div>
        </div>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end
  end
end
