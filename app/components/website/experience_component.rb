module Website
  class ExperienceComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="experiencia" class="bg-stone px-[max(5vw,18px)] py-16 sm:py-24">
        <div class="mx-auto grid max-w-6xl items-center gap-10 lg:grid-cols-2 lg:gap-20">
          <div class="overflow-hidden rounded-card">
            <%= helpers.responsive_image_tag "website/cliente-degrade", alt: t(".image_alt"), loading: "lazy",
                  sizes: "(min-width: 1024px) 50vw, 100vw",
                  class: "aspect-[4/5] w-full object-cover object-[center_55%]" %>
          </div>
          <div>
            <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t(".title") %></h2>
            <p class="mt-5 text-lg text-mute"><%= t(".lead") %></p>
            <ul class="mt-8 space-y-5">
              <% t(".values").each do |value| %>
                <li class="border-l-2 border-ink pl-5"><p class="font-semibold"><%= value[:title] %></p><p class="text-mute"><%= value[:text] %></p></li>
              <% end %>
            </ul>
          </div>
        </div>
      </section>
    ERB
  end
end
