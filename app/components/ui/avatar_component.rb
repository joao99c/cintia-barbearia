module Ui
  class AvatarComponent < ApplicationComponent
    SIZES = { sm: "size-8 text-xs", md: "size-10 text-sm", lg: "size-16 text-xl" }.freeze

    def initialize(name:, color: "#0a0a0a", size: :md)
      @name = name.to_s
      @color = color
      @size = size
    end

    def call
      tag.span(initials, class: cx("inline-grid shrink-0 place-items-center rounded-full font-bold text-paper", SIZES.fetch(@size)),
                         style: "background-color: #{ERB::Util.html_escape(@color)}", aria: { hidden: true })
    end

    private

    def initials = @name.split.map { |part| part[0] }.first(2).join.upcase
  end
end
