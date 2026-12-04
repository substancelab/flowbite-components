# frozen_string_literal: true

module Flowbite
  class Dropdown
    # Renders the chevron-down icon shown on a dropdown's trigger button.
    #
    # This is automatically used by {Flowbite::Dropdown}, but can be used
    # standalone if needed.
    #
    # @example Standalone usage
    #   <%= render Flowbite::Dropdown::ChevronIcon.new %>
    class ChevronIcon < ViewComponent::Base
      def call
        tag.svg(
          class: "w-4 h-4 ms-1.5 -me-0.5",
          "aria-hidden": "true",
          xmlns: "http://www.w3.org/2000/svg",
          width: "24",
          height: "24",
          fill: "none",
          viewBox: "0 0 24 24"
        ) do
          tag.path(
            stroke: "currentColor",
            "stroke-linecap": "round",
            "stroke-linejoin": "round",
            "stroke-width": "2",
            d: "m19 9-7 7-7-7"
          )
        end
      end
    end
  end
end
