module Website
  class HeroComponent < ApplicationComponent
    FACTS = [
      [ "Consulta", "incluída em todos os cortes" ],
      [ "Sem pressa", "o tempo que o teu corte pede" ],
      [ "24 horas", "para marcares online" ]
    ].freeze

    erb_template <<~'ERB'
      <section id="inicio" class="px-[max(5vw,18px)] pt-8 pb-12 sm:pt-14 sm:pb-20">
        <div class="mx-auto grid max-w-6xl items-center gap-8 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.05fr)] lg:gap-16">
          <div class="order-2 lg:order-1">
            <h1 class="text-[clamp(36px,6.2vw,76px)] leading-[1.02] font-extrabold tracking-tight"><%= @business.tagline.presence || "Sai daqui exatamente como imaginaste." %></h1>
            <p class="mt-5 max-w-[52ch] text-lg text-mute">Cortes, riscos, barba e tratamento facial, feitos com calma por quem ouve antes de cortar. Traz uma foto, ou deixa-te aconselhar.</p>
            <div class="mt-8 flex flex-wrap gap-3">
              <%= render Website::BookButtonComponent.new(size: :lg) %>
              <%= render(Ui::ButtonComponent.new(href: "#servicos", variant: :secondary, size: :lg)) { "Ver serviços e preços" } %>
            </div>
            <dl class="mt-10 grid border-t border-line sm:grid-cols-3">
              <% FACTS.each_with_index do |(title, text), index| %>
                <div class="<%= cx("py-3 sm:py-4", index.positive? ? "border-t border-line sm:border-t-0 sm:border-l sm:pl-4" : "sm:pr-4") %>">
                  <dt class="text-xl font-bold [font-stretch:118%]"><%= title %></dt>
                  <dd class="text-sm text-mute"><%= text %></dd>
                </div>
              <% end %>
            </dl>
          </div>
          <div class="order-1 overflow-hidden rounded-card bg-stone lg:order-2">
            <%= image_tag "website/navalha.jpg", alt: "Cíntia Silva com uma navalha de barbeiro",
                  class: "aspect-[4/3] w-full object-cover object-[center_35%] grayscale lg:aspect-[5/6]" %>
          </div>
        </div>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end
  end
end
