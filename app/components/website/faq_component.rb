module Website
  class FaqComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="perguntas" class="px-[max(5vw,18px)] pb-16 sm:pb-24">
        <div class="mx-auto grid max-w-6xl gap-8 lg:grid-cols-[minmax(0,0.8fr)_minmax(0,1.2fr)] lg:gap-20">
          <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight">Perguntas frequentes</h2>
          <div class="divide-y divide-line border-y border-line">
            <% questions.each do |question, answer| %>
              <details class="group py-2">
                <summary class="flex min-h-11 cursor-pointer list-none items-center justify-between gap-4 py-2 text-lg font-semibold">
                  <%= question %>
                  <span class="text-2xl text-mute transition-transform group-open:rotate-45" aria-hidden="true">+</span>
                </summary>
                <p class="pb-3 text-mute"><%= answer %></p>
              </details>
            <% end %>
          </div>
        </div>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end

    private

    def questions
      [
        [ "Posso aparecer sem marcação?", "Se houver uma cadeira livre, sim. Para garantires a tua hora, marca online." ],
        [ "Não sei que corte quero. E agora?", "É para isso que serve a conversa no início de cada corte. Traz uma fotografia ou deixa-te aconselhar." ],
        [ "Porque recebo um código no telemóvel?", "Para confirmar que a marcação é tua. Assim cada hora marcada é de alguém que vem mesmo." ],
        [ "Como desmarco?", "Pelo link que recebes na confirmação, até #{@business.cancellation_notice_hours} horas antes." ],
        [ "Como posso pagar?", "Pagas na barbearia, no fim do serviço." ]
      ]
    end
  end
end
