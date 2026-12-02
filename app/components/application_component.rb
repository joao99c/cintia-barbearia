# Base de todos os componentes de interface.
# Regras da casa:
#  - cada componente recebe tudo o que precisa no initialize (sem ir à base de dados);
#  - estilos só com as classes do tema (app/assets/tailwind/theme.css);
#  - variantes declaradas em constantes, para mudar o design num só sítio.
class ApplicationComponent < ViewComponent::Base
  include Rails.application.routes.url_helpers

  private

  def cx(*classes) = helpers.class_names(*classes)
end
