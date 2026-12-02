module Website
  class PrivacyComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="privacidade" class="px-[max(5vw,18px)] pb-16">
        <details class="mx-auto max-w-6xl border-t border-line pt-4">
          <summary class="min-h-11 cursor-pointer py-2 text-lg font-semibold"><%= t(".title") %></summary>
          <div class="max-w-[72ch] space-y-3 pb-4 text-mute">
            <p><%= t(".controller", name: @business.name) %></p>
            <% t(".sections").each do |section| %>
              <p><strong class="text-ink"><%= section[:title] %></strong> <%= section[:text] %></p>
            <% end %>
          </div>
        </details>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end
  end
end
