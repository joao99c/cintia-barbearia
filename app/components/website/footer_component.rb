module Website
  class FooterComponent < ApplicationComponent
    erb_template <<~'ERB'
      <footer class="bg-ink px-[max(5vw,18px)] pt-14 pb-8 text-paper/75">
        <div class="mx-auto grid max-w-6xl gap-8 sm:grid-cols-2 lg:grid-cols-[1.4fr_1fr_1fr]">
          <div>
            <p class="text-xl font-extrabold tracking-[0.16em] text-paper [font-stretch:125%]"><%= @business.name.upcase %></p>
            <p class="mt-3 max-w-xs text-sm">Cortes, riscos, barba e tratamento facial. Uma pessoa de cada vez.</p>
          </div>
          <div>
            <p class="mb-3 font-semibold text-paper">Navegar</p>
            <ul class="space-y-1.5 text-sm">
              <% Website::NavComponent::LINKS.each do |label, href| %><li><a href="<%= href %>" class="no-underline hover:text-paper hover:underline"><%= label %></a></li><% end %>
            </ul>
          </div>
          <div>
            <p class="mb-3 font-semibold text-paper"><%= t("opening_hours.title") %></p>
            <ul class="space-y-1.5 text-sm">
              <% @opening_hours.each do |group| %><li><%= helpers.opening_days_label(group) %>: <%= helpers.opening_time_label(group).downcase_first %></li><% end %>
            </ul>
          </div>
        </div>
        <div class="mx-auto mt-12 flex max-w-6xl flex-wrap justify-between gap-3 border-t border-paper/15 pt-5 text-xs text-paper/55">
          <span>© <%= Date.current.year %> <%= @business.name %></span>
          <span class="flex flex-wrap gap-4">
            <a href="#privacidade" class="no-underline hover:text-paper">Política de privacidade</a>
            <a href="https://www.livroreclamacoes.pt/" class="no-underline hover:text-paper" rel="noopener">Livro de Reclamações</a>
            <%= link_to "Área reservada", new_session_path, class: "no-underline hover:text-paper" %>
          </span>
        </div>
      </footer>
    ERB

    def initialize(business:, opening_hours:)
      @business = business
      @opening_hours = opening_hours
    end
  end
end
