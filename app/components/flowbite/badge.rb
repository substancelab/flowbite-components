# frozen_string_literal: true

module Flowbite
  # Renders a badge component for displaying labels, counts, or status
  # indicators.
  #
  # @example Basic usage
  #  <%= render(Flowbite::Badge.new) { "Default" } %>
  #
  # @example With border
  #  <%= render(Flowbite::Badge.new(bordered: true, style: :success)) { "Success" } %>
  #
  # @see https://flowbite.com/docs/components/badge/
  # @lookbook_embed BadgePreview
  class Badge < ViewComponent::Base
    SIZES = {
      default: ["text-xs", "font-medium", "px-1.5", "py-0.5"],
      lg: ["text-sm", "font-medium", "px-2", "py-1"]
    }.freeze

    BORDER_CLASSES = {
      alternative: ["border", "border-default"],
      brand: ["border", "border-brand-subtle"],
      danger: ["border", "border-danger-subtle"],
      gray: ["border", "border-default-medium"],
      success: ["border", "border-success-subtle"],
      warning: ["border", "border-warning-subtle"]
    }.freeze

    # Only applied when the badge is rendered as a link.
    HOVER_CLASSES = {
      alternative: ["hover:bg-neutral-secondary-medium"],
      brand: ["hover:bg-brand-soft"],
      danger: ["hover:bg-danger-medium"],
      gray: ["hover:bg-neutral-tertiary-medium"],
      success: ["hover:bg-success-medium"],
      warning: ["hover:bg-warning-medium"]
    }.freeze

    class << self
      def classes(size: :default, state: :default, style: :brand)
        styles.fetch(style).fetch(state) + sizes.fetch(size)
      end

      def sizes
        SIZES
      end

      # rubocop:disable Layout/LineLength
      def styles
        Flowbite::Styles.from_hash({
          alternative: {
            default: ["bg-neutral-primary-soft", "rounded", "text-heading"]
          },
          brand: {
            default: ["bg-brand-softer", "rounded", "text-fg-brand-strong"]
          },
          danger: {
            default: ["bg-danger-soft", "rounded", "text-fg-danger-strong"]
          },
          gray: {
            default: ["bg-neutral-secondary-medium", "rounded", "text-heading"]
          },
          success: {
            default: ["bg-success-soft", "rounded", "text-fg-success-strong"]
          },
          warning: {
            default: ["bg-warning-soft", "rounded", "text-fg-warning"]
          }
        }.freeze)
      end
      # rubocop:enable Layout/LineLength
    end

    attr_reader :options

    # @param bordered [Boolean] Whether to add a border to the badge.
    # @param class [String, Array<String>] Additional CSS classes.
    # @param dot [Boolean] Whether to show a dot indicator.
    # @param href [String] If provided, renders the badge as a link.
    # @param size [Symbol] The size of the badge (:default or :lg).
    # @param style [Symbol] The color style (:alternative, :brand, :danger,
    #   :gray, :success, :warning).
    def initialize(bordered: false, class: nil, dot: false, href: nil,
      size: :default, style: :brand, **options)
      @bordered = bordered
      @class = Array.wrap(binding.local_variable_get(:class))
      @dot = dot
      @href = href
      @size = size
      @style = style
      @options = options
    end

    def bordered?
      !!@bordered
    end

    def dot?
      !!@dot
    end

    def link?
      @href.present?
    end

    private

    def classes
      result = self.class.classes(size: @size, state: :default, style: @style)
      result += BORDER_CLASSES.fetch(@style) if bordered?
      result += HOVER_CLASSES.fetch(@style) if link?
      result += ["inline-flex", "items-center"] if dot?
      result + @class
    end

    def tag_name
      link? ? :a : :span
    end

    def tag_options
      opts = {class: classes}
      opts[:href] = @href if link?
      opts.merge(options)
    end
  end
end
