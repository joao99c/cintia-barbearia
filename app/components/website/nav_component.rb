module Website
  class NavComponent < ApplicationComponent
    SECTIONS = { experience: "#experiencia", services: "#servicos", team: "#equipa", visit: "#visitar" }.freeze

    # [["A experiência", "#experiencia"], ...] — usado também no rodapé.
    def self.links = SECTIONS.map { |key, anchor| [ I18n.t("#{i18n_scope}.links.#{key}"), anchor ] }

    erb_template <<~'ERB'
      <header class="sticky top-0 z-30 border-b border-line bg-paper/95 backdrop-blur" data-controller="menu">
        <div class="mx-auto flex max-w-6xl flex-wrap items-center gap-x-8 gap-y-2 px-[max(5vw,18px)] py-3">
          <a href="#inicio" class="mr-auto grid leading-none no-underline">
            <span class="text-xl font-extrabold tracking-[0.16em] [font-stretch:125%] sm:text-2xl"><%= wordmark %></span>
            <span class="mt-1 text-[11px] tracking-[0.42em] text-mute"><%= t(".subtitle") %></span>
          </a>
          <nav class="hidden gap-6 lg:flex" aria-label="<%= t(".sections") %>">
            <% self.class.links.each do |label, href| %><a href="<%= href %>" class="py-2 text-[15px] text-mute no-underline hover:text-ink"><%= label %></a><% end %>
          </nav>
          <%= render Website::BookButtonComponent.new(label: t(".book"), size: :sm, class: "hidden sm:inline-flex") %>
          <button type="button" data-action="menu#toggle" data-menu-target="button" aria-expanded="false" aria-controls="site-menu"
                  class="grid size-11 place-items-center rounded-full border border-ink lg:hidden" aria-label="<%= t(".open_menu") %>">
            <%= render Ui::IconComponent.new(:menu) %>
          </button>
          <nav id="site-menu" data-menu-target="panel" hidden class="w-full border-t border-line pb-2 lg:hidden" aria-label="<%= t(".sections") %>">
            <% self.class.links.each do |label, href| %>
              <a href="<%= href %>" data-action="menu#close" class="block border-b border-line py-3 text-lg no-underline"><%= label %></a>
            <% end %>
          </nav>
        </div>
      </header>
    ERB

    def initialize(business:)
      @business = business
    end

    private

    # "Cíntia Silva Barbearia" -> "CÍNTIA SILVA"
    def wordmark = @business.name.sub(/\s*barbearia\s*/i, " ").strip.upcase
  end
end
