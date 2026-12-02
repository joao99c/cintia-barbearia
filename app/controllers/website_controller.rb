# Website público da barbearia. Os serviços, preços, equipa e horário vêm da
# base de dados, por isso o site está sempre igual ao que se pode marcar.
#
# Os dados só são lidos se o fragmento não estiver em cache (helpers abaixo,
# chamados dentro dos blocos `cache` da view; chaves em WebsiteHelper).
class WebsiteController < ApplicationController
  allow_unauthenticated_access
  layout "website"

  helper_method :categories, :team, :opening_hours

  def show; end

  private

  def categories = @categories ||= ServiceCategory.for_menu

  def team = @team ||= User.bookable.ordered.to_a

  def opening_hours = @opening_hours ||= OpeningHours.new(team).grouped
end
