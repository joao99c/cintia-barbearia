# Equipa, lida da base de dados (colaboradores que aceitam marcações).
module Website
  class TeamComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="equipa" class="bg-stone px-[max(5vw,18px)] py-16 sm:py-24">
        <div class="mx-auto max-w-6xl">
          <h2 class="mb-10 text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t(".title") %></h2>
          <div class="grid gap-6 sm:grid-cols-2">
            <% @members.each do |member| %>
              <article class="overflow-hidden rounded-card bg-paper shadow-card">
                <% if member.photo_path.present? %>
                  <%= helpers.responsive_image_tag member.photo_path, alt: t(".photo_alt", name: member.name), loading: "lazy",
                        sizes: "(min-width: 640px) 50vw, 100vw", class: "aspect-[4/3] w-full object-cover object-[center_35%] grayscale" %>
                <% else %>
                  <div class="grid aspect-[4/3] place-items-center bg-ink/5"><%= render Ui::AvatarComponent.new(name: member.name, color: member.color, size: :lg) %></div>
                <% end %>
                <div class="space-y-3 p-6">
                  <h3 class="text-2xl font-extrabold"><%= member.name %></h3>
                  <% if member.bio.present? %><p class="text-mute"><%= member.bio %></p><% end %>
                  <%= render Website::BookButtonComponent.new(label: t(".book_with", name: member.first_name), variant: :secondary, size: :sm) %>
                </div>
              </article>
            <% end %>
          </div>
        </div>
      </section>
    ERB

    def initialize(members:)
      @members = members
    end

    def render? = @members.any?
  end
end
