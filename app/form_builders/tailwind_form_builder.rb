# Form builder da aplicação: cada campo sai já com etiqueta, estilo e erros,
# através do Ui::FieldComponent. Muda-se o aspeto de TODOS os formulários aqui.
class TailwindFormBuilder < ActionView::Helpers::FormBuilder
  TEXT_FIELDS = %i[text_field email_field password_field telephone_field number_field date_field
                   time_field datetime_local_field search_field url_field].freeze

  TEXT_FIELDS.each do |method_name|
    define_method(method_name) do |attribute, options = {}|
      field(attribute, options) { |opts| super(attribute, opts) }
    end
  end

  def text_area(attribute, options = {})
    field(attribute, options.reverse_merge(rows: 4)) { |opts| super(attribute, opts) }
  end

  def select(attribute, choices = nil, options = {}, html_options = {})
    field(attribute, html_options.merge(options.slice(:label, :hint))) do |opts|
      super(attribute, choices, options.except(:label, :hint), opts)
    end
  end

  def collection_select(attribute, collection, value_method, text_method, options = {}, html_options = {})
    field(attribute, html_options.merge(options.slice(:label, :hint))) do |opts|
      super(attribute, collection, value_method, text_method, options.except(:label, :hint), opts)
    end
  end

  # Caixa de seleção com o texto ao lado (para booleanos).
  def check_box(attribute, options = {}, checked_value = "1", unchecked_value = "0")
    label_text = options.delete(:label) || label_for(attribute)
    hint = options.delete(:hint)
    box = super(attribute, options.merge(class: "mt-0.5 size-5 rounded border-line accent-ink"), checked_value, unchecked_value)
    @template.tag.label(class: "flex items-start gap-3 py-1") do
      @template.safe_join([ box, @template.tag.span(class: "text-sm") { @template.safe_join([ @template.tag.span(label_text, class: "font-semibold"), (@template.tag.span(" — #{hint}", class: "text-mute") if hint) ].compact) } ])
    end
  end

  def submit(value = nil, options = {})
    variant = options.delete(:variant) || :primary
    @template.render(Ui::ButtonComponent.new(type: "submit", variant: variant, **options)) { value || submit_default_value }
  end

  private

  def field(attribute, options)
    label_text = options.key?(:label) ? options.delete(:label) : label_for(attribute)
    hint = options.delete(:hint)
    wrapper_class = options.delete(:wrapper_class)
    input_id = options[:id] || field_id(attribute)
    errors = object.respond_to?(:errors) ? object.errors[attribute] : []

    options[:class] = @template.class_names(Ui::FieldComponent::INPUT, options[:class])
    options[:id] = input_id
    options[:"aria-invalid"] = true if errors.any?
    options[:"aria-describedby"] = "#{input_id}_error" if errors.any?

    @template.render(Ui::FieldComponent.new(label: label_text, input_id: input_id, errors: errors, hint: hint, class: wrapper_class)) do
      yield(options)
    end
  end

  def label_for(attribute)
    return object.class.human_attribute_name(attribute) if object.class.respond_to?(:human_attribute_name)

    I18n.t("helpers.label.#{object_name.presence || 'form'}.#{attribute}", default: attribute.to_s.humanize)
  end
end
