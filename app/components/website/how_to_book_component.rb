module Website
  class HowToBookComponent < ApplicationComponent
    STEPS = [
      [ "Escolhe o serviço", "Com o preço e a duração à vista." ],
      [ "Escolhe o dia e a hora", "Só aparecem as horas que estão mesmo livres." ],
      [ "Confirma no telemóvel", "Recebes a confirmação e, na véspera, um lembrete." ]
    ].freeze

    erb_template <<~'ERB'
      <section class="bg-ink px-[max(5vw,18px)] py-16 text-paper sm:py-24">
        <div class="mx-auto max-w-6xl">
          <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight">Marcar demora menos de um minuto.</h2>
          <p class="mt-3 max-w-[56ch] text-lg text-paper/70">Vês as horas livres em tempo real, escolhes a que te dá jeito e está feito.</p>
          <ol class="mt-12 grid gap-8 md:grid-cols-3">
            <% STEPS.each_with_index do |(title, text), index| %>
              <li class="border-t border-paper/25 pt-5">
                <span class="block text-5xl font-extrabold [font-stretch:125%]"><%= index + 1 %></span>
                <p class="mt-4 text-lg font-semibold"><%= title %></p>
                <p class="text-paper/70"><%= text %></p>
              </li>
            <% end %>
          </ol>
          <p class="mt-10 max-w-3xl rounded-card border border-paper/25 px-6 py-5 text-paper/80">
            <strong class="text-paper">Não vais conseguir vir?</strong>
            Desmarca pelo link da confirmação até <%= @hours %> horas antes. Assim a tua hora fica livre para outra pessoa.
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
