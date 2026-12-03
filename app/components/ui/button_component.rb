# A button, or a link that looks like a button.
#   render(Ui::ButtonComponent.new(href: admin_services_path)) { "See services" }
#   render(Ui::ButtonComponent.new(variant: :secondary, type: "submit")) { "Save" }
#   render(Ui::ButtonComponent.new(href: path, method: :delete, variant: :danger, confirm: "Are you sure?")) { "Delete" }
module Ui
  class ButtonComponent < ApplicationComponent
    VARIANTS = {
      primary: "bg-ink text-paper hover:bg-accent border-ink hover:border-accent",
      secondary: "bg-paper text-ink border-ink hover:bg-ink hover:text-paper",
      ghost: "bg-transparent text-ink border-transparent hover:bg-stone",
      danger: "bg-paper text-danger border-danger/40 hover:bg-danger hover:text-paper",
      light: "bg-paper text-ink border-paper hover:bg-stone"
    }.freeze
    SIZES = {
      sm: "min-h-9 px-3.5 text-sm",
      md: "min-h-11 px-5 text-[15px]",
      lg: "min-h-13 px-7 text-base"
    }.freeze

    def initialize(href: nil, method: nil, variant: :primary, size: :md, type: "button", full: false, confirm: nil, data: {}, **attributes)
      @href = href
      @method = method
      @variant = variant
      @size = size
      @type = type
      @full = full
      @confirm = confirm
      @data = data
      @attributes = attributes
    end

    def call
      if @href && @method
        helpers.button_to(@href, method: @method, class: classes, form: { data: form_data }, data: @data, **@attributes) { content }
      elsif @href
        helpers.link_to(content, @href, class: classes, data: @data, **@attributes)
      else
        helpers.tag.button(content, type: @type, class: classes, data: @data, **@attributes)
      end
    end

    private

    def form_data = @confirm ? { turbo_confirm: @confirm } : {}

    def classes
      cx(
        "inline-flex items-center justify-center gap-2 rounded-full border font-semibold no-underline",
        "transition-colors cursor-pointer disabled:opacity-50 disabled:pointer-events-none",
        VARIANTS.fetch(@variant), SIZES.fetch(@size), { "w-full" => @full }, @attributes.delete(:class)
      )
    end
  end
end
