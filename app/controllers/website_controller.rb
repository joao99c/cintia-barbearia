# The shop's public website. Services, prices, team and opening hours come from the
# database, so the site always matches what can be booked.
#
# Data is only read when the fragment is not cached (helpers below,
# called inside the view's `cache` blocks; keys in WebsiteHelper).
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
