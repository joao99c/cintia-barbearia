# The website's "Book" button: opens the booking dialog (Stimulus booking-modal).
# Without JavaScript, it works as a normal link to /book.
module Website
  class BookButtonComponent < ApplicationComponent
    def initialize(label: nil, service: nil, variant: :primary, size: :md, full: false, class: nil)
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
      )) { @label || t(".label") }
    end
  end
end
