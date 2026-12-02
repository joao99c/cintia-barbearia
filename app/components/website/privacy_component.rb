module Website
  class PrivacyComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="privacidade" class="px-[max(5vw,18px)] pb-16">
        <details class="mx-auto max-w-6xl border-t border-line pt-4">
          <summary class="min-h-11 cursor-pointer py-2 text-lg font-semibold">Política de privacidade</summary>
          <div class="max-w-[72ch] space-y-3 pb-4 text-mute">
            <p><%= @business.name %> é responsável pelos dados recolhidos neste site e no sistema de marcações.</p>
            <p><strong class="text-ink">Que dados recolhemos:</strong> nome, número de telemóvel e, se o indicares, email.</p>
            <p><strong class="text-ink">Para quê:</strong> gerir a tua marcação, confirmar o teu número com um código e enviar lembretes.</p>
            <p><strong class="text-ink">Quem os trata por nós:</strong> o fornecedor de envio de SMS e, se a barbearia o usar, o Google Calendar, apenas para estes fins.</p>
            <p><strong class="text-ink">Os teus direitos:</strong> acesso, correção e eliminação dos teus dados, pedindo à barbearia. Podes também apresentar queixa à CNPD.</p>
          </div>
        </details>
      </section>
    ERB

    def initialize(business:)
      @business = business
    end
  end
end
