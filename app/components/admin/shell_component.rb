# Estrutura do backoffice: barra lateral no computador, barra de separadores
# em baixo no telemóvel (alcance do polegar) e menu "Mais" para o resto.
module Admin
  class ShellComponent < ApplicationComponent
    Item = Data.define(:key, :path, :icon, :owner_only, :primary) do
      def label = I18n.t("admin.shell_component.items.#{key}")
    end

    def initialize(user:, business:, current_path:)
      @user = user
      @business = business
      @current_path = current_path
    end

    def items
      [
        Item.new(:dashboard, admin_root_path, :home, false, true),
        Item.new(:agenda, admin_agenda_path, :calendar, false, true),
        Item.new(:bookings, admin_bookings_path, :list, false, true),
        Item.new(:clients, admin_clients_path, :user, false, true),
        Item.new(:services, admin_services_path, :scissors, false, false),
        Item.new(:team, admin_team_members_path, :users, false, false),
        Item.new(:google_calendar, admin_google_calendar_path, :link, false, false),
        Item.new(:settings, edit_admin_settings_path, :settings, true, false)
      ].reject { |item| item.owner_only && !@user.owner? }
    end

    def primary_items = items.select(&:primary)

    def secondary_items = items.reject(&:primary)

    def active?(item)
      item.path == admin_root_path ? @current_path == item.path : @current_path.start_with?(item.path.split("/edit").first)
    end

    def link_classes(item, compact: false)
      base = compact ? "flex flex-col items-center gap-1 px-2 py-2 text-[11px] font-semibold" : "flex items-center gap-3 rounded-control px-3 py-2.5 text-[15px] font-medium"
      cx(base, "no-underline transition-colors",
         active?(item) ? (compact ? "text-ink" : "bg-ink text-paper") : (compact ? "text-mute" : "text-mute hover:bg-stone hover:text-ink"))
    end
  end
end
