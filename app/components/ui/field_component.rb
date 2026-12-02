# Invólucro de um campo de formulário: etiqueta, ajuda e erros.
# Usado pelo TailwindFormBuilder, por isso os formulários ficam curtos:
#   <%= f.text_field :name %>
module Ui
  class FieldComponent < ApplicationComponent
    INPUT = "block w-full rounded-control border border-line bg-paper px-3.5 py-2.5 text-base text-ink " \
            "placeholder:text-mute/70 focus:border-ink focus:outline-none focus:ring-2 focus:ring-ink/10 " \
            "aria-[invalid=true]:border-danger".freeze

    erb_template <<~'ERB'
      <div class="<%= cx("space-y-1.5", @class) %>">
        <% if @label %><label for="<%= @input_id %>" class="block text-sm font-semibold"><%= @label %></label><% end %>
        <%= content %>
        <% if @errors.any? %>
          <p class="text-sm text-danger" id="<%= @input_id %>_error"><%= @errors.to_sentence %></p>
        <% elsif @hint %>
          <p class="text-sm text-mute"><%= @hint %></p>
        <% end %>
      </div>
    ERB

    def initialize(label:, input_id:, errors: [], hint: nil, class: nil)
      @label = label
      @input_id = input_id
      @errors = errors
      @hint = hint
      @class = binding.local_variable_get(:class)
    end
  end
end
