# Opening hours (derived from the team's schedules) and contacts.
module Website
  class VisitComponent < ApplicationComponent
    erb_template <<~'ERB'
      <section id="visit" class="px-[max(5vw,18px)] py-16 sm:py-24">
        <div class="mx-auto grid max-w-6xl gap-12 lg:grid-cols-2">
          <div>
            <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t("opening_hours.title") %></h2>
            <ul class="mt-6">
              <% @opening_hours.each do |group| %>
                <li class="<%= cx("flex justify-between gap-4 border-b border-line py-3", "font-semibold text-accent" => group.include?(@today_wday)) %>">
                  <span><%= helpers.opening_days_label(group) %></span>
                  <span class="<%= cx("whitespace-nowrap [font-variant-numeric:tabular-nums]", group.open? ? "font-semibold" : "text-mute") %>"><%= helpers.opening_time_label(group) %></span>
                </li>
              <% end %>
            </ul>
          </div>
          <div>
            <h2 class="text-[clamp(32px,4.2vw,50px)] leading-[1.05] font-extrabold tracking-tight"><%= t(".title") %></h2>
            <dl class="mt-6 grid gap-5 sm:grid-cols-2">
              <% contacts.each do |label, value, href| %>
                <div>
                  <dt class="text-sm text-mute"><%= label %></dt>
                  <dd class="mt-0.5 font-semibold [overflow-wrap:anywhere]"><%= href ? link_to(value, href) : value %></dd>
                </div>
              <% end %>
            </dl>
            <% if @business.address.present? %>
              <%= render(Ui::ButtonComponent.new(href: "https://www.google.com/maps/search/?api=1&query=#{ERB::Util.url_encode(@business.address)}", variant: :secondary, class: "mt-8", target: "_blank", rel: "noopener")) { t(".open_maps") } %>
            <% end %>
          </div>
        </div>
      </section>
    ERB

    def initialize(business:, opening_hours:)
      @business = business
      @opening_hours = opening_hours
      @today_wday = business.today.wday
    end

    private

    def contacts
      missing = t(".missing")
      handle = @business.instagram.to_s.delete("@")
      [
        [ t(".address"), @business.address.presence || missing, nil ],
        [ t(".phone"), @business.phone.presence || missing, (@business.phone.present? ? "tel:#{@business.phone.delete(' ')}" : nil) ],
        [ t(".email"), @business.email.presence || missing, (@business.email.present? ? "mailto:#{@business.email}" : nil) ],
        [ t(".instagram"), handle.present? ? "@#{handle}" : missing, (handle.present? ? "https://www.instagram.com/#{handle}/" : nil) ]
      ]
    end
  end
end
