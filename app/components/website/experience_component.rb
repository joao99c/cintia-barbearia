module Website
  class ExperienceComponent < ApplicationComponent
    VALUES = [
      [ "Primeiro, ouvimos-te", "Formato do rosto, tipo de cabelo, remoinhos, o teu dia a dia. Decidimos juntos antes de começar." ],
      [ "Depois, cortamos com calma", "Tesoura, máquina e navalha, com todo o cuidado nos acabamentos." ],
      [ "No fim, ensinamos-te a pentear", "Um corte tem de ficar bem no teu espelho, não só no nosso." ],
      [ "Conversa ou silêncio, tu escolhes", "Há dias para pôr a conversa em dia e dias para fechar os olhos." ]
    ].freeze

    erb_template <<~'ERB'
      <section id="experiencia" class="bg-stone px-[max(5vw,18px)] py-16 sm:py-24">
        <div class="mx-auto grid max-w-6xl items-center gap-10 lg:grid-cols-2 lg:gap-20">
          <div class="overflow-hidden rounded-card">
            <%= image_tag "website/cliente-degrade.jpg", alt: "Cliente de perfil com degradê baixo", loading: "lazy",
                  class: "aspect-[4/5] w-full object-cover object-[center_55%] grayscale" %>
          </div>
          <div>
            <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight">Um bom corte começa antes da tesoura.</h2>
            <p class="mt-5 text-lg text-mute">A maior parte dos cortes que correm mal correm mal nos primeiros dois minutos, quando ninguém pergunta nada. Aqui, essa conversa é a parte mais importante.</p>
            <ul class="mt-8 space-y-5">
              <% VALUES.each do |title, text| %>
                <li class="border-l-2 border-ink pl-5"><p class="font-semibold"><%= title %></p><p class="text-mute"><%= text %></p></li>
              <% end %>
            </ul>
          </div>
        </div>
      </section>
    ERB
  end
end
