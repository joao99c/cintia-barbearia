# Base de todos os componentes de interface.
# Regras da casa:
#  - cada componente recebe tudo o que precisa no initialize (sem ir à base de dados);
#  - estilos só com as classes do tema (app/assets/tailwind/theme.css);
#  - variantes declaradas em constantes, para mudar o design num só sítio;
#  - textos em config/locales: t(".titulo") num componente procura "website.hero_component.titulo"
#    (o mesmo esquema que o i18n-tasks usa para app/components).
class ApplicationComponent < ViewComponent::Base
  include Rails.application.routes.url_helpers

  def self.i18n_scope = name.underscore.tr("/", ".")

  def translate(key, **options)
    key = "#{self.class.i18n_scope}#{key}" if key.is_a?(String) && key.start_with?(".")
    helpers.translate(key, **options)
  end
  alias t translate

  private

  def cx(*classes) = helpers.class_names(*classes)
end
