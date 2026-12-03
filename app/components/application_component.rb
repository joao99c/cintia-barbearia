# Base for every UI component.
# House rules:
#  - each component gets everything it needs in initialize (no database access);
#  - styles only with the theme classes (app/assets/tailwind/theme.css);
#  - variants declared as constants, so the design changes in one place;
#  - texts in config/locales: t(".title") in a component looks up "website.hero_component.title"
#    (the same scheme i18n-tasks uses for app/components).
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
