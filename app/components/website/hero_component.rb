module Website
  class HeroComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="home" class="px-[max(5vw,18px)] pt-8 pb-12 sm:pt-14 sm:pb-20">
        <div class="mx-auto grid max-w-6xl items-center gap-8 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.05fr)] lg:gap-16">
          <div class="order-2 lg:order-1">
            <h1 class="text-[clamp(36px,6.2vw,76px)] leading-[1.02] font-extrabold tracking-tight"><%= @business.tagline.presence || t(".title") %></h1>
            <p class="mt-5 max-w-[52ch] text-lg text-mute"><%= t(".lead") %></p>
            <div class="mt-8 flex flex-wrap gap-3">
              <%= render Website::BookButtonComponent.new(size: :lg) %>
              <%= render(Ui::ButtonComponent.new(href: "#services", variant: :secondary, size: :lg)) { t(".see_services") } %>
            </div>
            <dl class="mt-10 grid border-t border-line sm:grid-cols-3">
              <% t(".facts").each_with_index do |fact, index| %>
                <div class="<%= cx("py-3 sm:py-4", index.positive? ? "border-t border-line sm:border-t-0 sm:border-l sm:pl-4" : "sm:pr-4") %>">
                  <dt class="text-xl font-bold [font-stretch:118%]"><%= fact[:title] %></dt>
                  <dd class="text-sm text-mute"><%= fact[:text] %></dd>
                </div>
              <% end %>
            </dl>
          </div>
          <div class="order-1 overflow-hidden rounded-card bg-stone lg:order-2">
            <%# Largest element above the fold: loads with high priority and no lazy loading. %>
            <%= helpers.responsive_image_tag "website/razor", alt: t(".image_alt"), fetchpriority: "high",
                  sizes: "(min-width: 1024px) 50vw, 100vw",
                  class: "aspect-[4/3] w-full object-cover object-[center_35%] lg:aspect-[5/6]" %>
          </div>
        </div>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end
  end
end
