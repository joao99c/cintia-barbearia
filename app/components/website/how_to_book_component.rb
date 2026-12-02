module Website
  class HowToBookComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section class="bg-ink px-[max(5vw,18px)] py-16 text-paper sm:py-24">
        <div class="mx-auto max-w-6xl">
          <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t(".title") %></h2>
          <p class="mt-3 max-w-[56ch] text-lg text-paper/70"><%= t(".lead") %></p>
          <ol class="mt-12 grid gap-8 md:grid-cols-3">
            <% t(".steps").each_with_index do |step, index| %>
              <li class="border-t border-paper/25 pt-5">
                <span class="block text-5xl font-extrabold [font-stretch:125%]"><%= index + 1 %></span>
                <p class="mt-4 text-lg font-semibold"><%= step[:title] %></p>
                <p class="text-paper/70"><%= step[:text] %></p>
              </li>
            <% end %>
          </ol>
          <p class="mt-10 max-w-3xl rounded-card border border-paper/25 px-6 py-5 text-paper/80">
            <strong class="text-paper"><%= t(".cancel_title") %></strong>
            <%= t(".cancel_text", count: @hours) %>
          </p>
          <div class="mt-8"><%= render Website::BookButtonComponent.new(variant: :light, size: :lg) %></div>
        </div>
      </section>
    ERB

    def initialize(cancellation_hours:)
      @hours = cancellation_hours
    end
  end
end
