# Botão "Marcar" do website: abre a janela de marcação (Stimulus booking-modal).
# Sem JavaScript, funciona como link normal para /marcar.
module Website
  class BookButtonComponent < ApplicationComponent
    def initialize(label: "Marcar o meu corte", service: nil, variant: :primary, size: :md, full: false, class: nil)
      @label = label
      @service = service
      @variant = variant
      @size = size
      @full = full
      @class = binding.local_variable_get(:class)
    end

    def call
      render(Ui::ButtonComponent.new(
        href: widget_start_path(service_id: @service&.id), variant: @variant, size: @size, full: @full, class: @class,
        data: { action: "booking-modal#open", booking_modal_service_id_param: @service&.id }
      )) { @label }
    end
  end
end
