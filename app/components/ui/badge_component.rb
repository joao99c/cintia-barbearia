module Ui
  class BadgeComponent < ApplicationComponent
    TONES = {
      neutral: "bg-stone text-ink",
      success: "bg-success-soft text-success",
      warning: "bg-warning-soft text-warning",
      danger: "bg-danger-soft text-danger",
      info: "bg-info-soft text-info",
      accent: "bg-accent-soft text-accent"
    }.freeze

    def initialize(tone: :neutral)
      @tone = tone
    end

    def call
      tag.span(content, class: cx("inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap", TONES.fetch(@tone)))
    end
  end
end
