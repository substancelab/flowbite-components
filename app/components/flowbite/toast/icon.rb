# frozen_string_literal: true

module Flowbite
  class Toast
    # Renders an icon for a toast notification.
    #
    # @param style [Symbol] The color style of the icon (:default, :success, :danger, :warning).
    class Icon < ViewComponent::Base
      class << self
        def classes(style: :default)
          styles.fetch(style).fetch(:classes)
        end

        def svg_path(style: :default)
          styles.fetch(style).fetch(:svg_path)
        end

        # rubocop:disable Layout/LineLength
        def styles
          {
            default: {
              classes: ["inline-flex", "items-center", "justify-center", "shrink-0", "w-7", "h-7", "text-fg-brand", "bg-brand-softer", "rounded"],
              svg_path: "M18.122 17.645a7.185 7.185 0 0 1-2.656 2.495 7.06 7.06 0 0 1-3.52.853 6.617 6.617 0 0 1-3.306-.718 6.73 6.73 0 0 1-2.54-2.266c-2.672-4.57.287-8.846.887-9.668A4.448 4.448 0 0 0 8.07 6.31 4.49 4.49 0 0 0 7.997 4c1.284.965 6.43 3.258 5.525 10.631 1.496-1.136 2.7-3.046 2.846-6.216 1.43 1.061 3.985 5.462 1.754 9.23Z"
            },
            success: {
              classes: ["inline-flex", "items-center", "justify-center", "shrink-0", "w-7", "h-7", "text-fg-success", "bg-success-soft", "rounded"],
              svg_path: "M5 11.917 9.724 16.5 19 7.5"
            },
            danger: {
              classes: ["inline-flex", "items-center", "justify-center", "shrink-0", "w-7", "h-7", "text-fg-danger", "bg-danger-soft", "rounded"],
              svg_path: "M6 18 17.94 6M18 18 6.06 6"
            },
            warning: {
              classes: ["inline-flex", "items-center", "justify-center", "shrink-0", "w-7", "h-7", "text-fg-warning", "bg-warning-soft", "rounded"],
              svg_path: "M12 13V8m0 8h.01M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"
            }
          }.freeze
        end
        # rubocop:enable Layout/LineLength
      end

      attr_reader :style

      def initialize(style: :default)
        @style = style
      end

      def container_classes
        self.class.classes(style: style)
      end

      def svg_path
        self.class.svg_path(style: style)
      end
    end
  end
end
