# Botão de marcação fixo no fundo do ecrã, só no telemóvel.
module Website
  class MobileBookBarComponent < ApplicationComponent
    def call
      tag.div(class: "fixed inset-x-3 bottom-[calc(12px+env(safe-area-inset-bottom))] z-20 shadow-float sm:hidden") do
        render Website::BookButtonComponent.new(full: true, size: :lg)
      end
    end
  end
end
