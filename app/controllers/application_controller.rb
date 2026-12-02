class ApplicationController < ActionController::Base
  include Authentication

  default_form_builder TailwindFormBuilder

  helper_method :business

  private

  def business = @business ||= Business.current
end
