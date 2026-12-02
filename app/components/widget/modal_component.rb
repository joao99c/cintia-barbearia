# Janela de marcação usada no website. O conteúdo é carregado no <turbo-frame>
# só quando o cliente carrega em "Marcar" (Stimulus: booking_modal_controller).
module Widget
  class ModalComponent < ApplicationComponent
    erb_template <<~'ERB'
      <dialog data-booking-modal-target="dialog" data-action="close->booking-modal#reset click->booking-modal#backdrop"
              aria-label="<%= t(".title") %>"
              class="m-0 h-dvh max-h-none w-full max-w-none bg-transparent p-0 backdrop:bg-ink/50 sm:m-auto sm:h-auto sm:max-h-[90dvh] sm:max-w-xl sm:rounded-card">
        <div class="flex h-full flex-col bg-paper sm:max-h-[90dvh] sm:rounded-card">
          <div class="flex items-center justify-between border-b border-line px-5 py-3">
            <p class="font-bold"><%= t(".title") %></p>
            <button type="button" data-action="booking-modal#close" class="grid size-10 place-items-center rounded-full hover:bg-stone" aria-label="<%= t(".close") %>">
              <%= render Ui::IconComponent.new(:x) %>
            </button>
          </div>
          <div class="flex-1 overflow-y-auto overscroll-contain px-5 py-5 pb-[calc(1.25rem+env(safe-area-inset-bottom))]">
            <turbo-frame id="booking" data-booking-modal-target="frame" data-start-url="<%= widget_start_path %>">
              <p class="py-16 text-center text-mute"><%= t(".loading") %></p>
            </turbo-frame>
          </div>
        </div>
      </dialog>
    ERB
  end
end
