# Website público da barbearia. Os serviços, preços, equipa e horário vêm da
# base de dados, por isso o site está sempre igual ao que se pode marcar.
class WebsiteController < ApplicationController
  allow_unauthenticated_access
  layout "website"

  def show
    @categories = ServiceCategory.for_menu
    @team = User.bookable.ordered
    @opening_hours = OpeningHours.new(@team).grouped
  end
end
