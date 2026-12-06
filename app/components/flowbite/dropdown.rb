# frozen_string_literal: true

module Flowbite
  # Renders a dropdown menu triggered by a button.
  #
  # The trigger is a {Flowbite::Button} showing the label by default. Use the
  # `trigger` slot to customize the button, ie to add CSS classes, or to
  # render another element, like an avatar or an icon, instead.
  #
  # By default the dropdown renders Flowbite's markup, with the menu hidden and
  # a `data-dropdown-toggle` attribute on the button, and leaves showing and
  # hiding the menu up to you, ie by loading flowbite.js.
  #
  # With `behavior: :stimulus` the menu is shown and hidden like flowbite.js
  # does, using the `flowbite--dropdown` and `flowbite--dropdown-trigger`
  # Stimulus controllers, which you install using
  #
  # ```sh
  # bin/rails generate flowbite_components:behavior dropdown
  # ```
  #
  # The button toggles the menu, and elements outside the dropdown show, hide,
  # or toggle it using the data attributes from `Dropdown.trigger_options`. The
  # menu is positioned next to the element showing it using Floating UI,
  # which the controller requires, and is hidden by clicking outside of it.
  #
  # @example Usage
  #   <%= render(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button")) do |dropdown| %>
  #     <% dropdown.with_item do %>
  #       <%= render(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" } %>
  #     <% end %>
  #     <% dropdown.with_item do %>
  #       <%= render(Flowbite::Dropdown::Item.new(href: "/settings")) { "Settings" } %>
  #     <% end %>
  #   <% end %>
  #
  # @example Using the bundled Stimulus controllers
  #   <%= render(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button")) do |dropdown| %>
  #     <% dropdown.with_item do %>
  #       <%= render(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" } %>
  #     <% end %>
  #   <% end %>
  #
  # @example Customizing the button
  #   <%= render(Flowbite::Dropdown.new(id: "user-menu")) do |dropdown| %>
  #     <% dropdown.with_trigger do %>
  #       <%= render(Flowbite::Button.new(**dropdown.default_trigger_options(class: "uppercase"))) do %>
  #         Dropdown button
  #         <%= render(Flowbite::Dropdown::ChevronIcon.new) %>
  #       <% end %>
  #     <% end %>
  #     <% dropdown.with_item do %>
  #       <%= render(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" } %>
  #     <% end %>
  #   <% end %>
  #
  # @example Using a custom trigger
  #   <%= render(Flowbite::Dropdown.new(id: "user-menu")) do |dropdown| %>
  #     <% dropdown.with_trigger do %>
  #       <%= tag.button(**dropdown.trigger_options(class: "rounded-full", type: "button")) do %>
  #         <%= render(Flowbite::Avatar.new(src: "/avatar.jpg")) %>
  #       <% end %>
  #     <% end %>
  #     <% dropdown.with_item do %>
  #       <%= render(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" } %>
  #     <% end %>
  #   <% end %>
  #
  # @viewcomponent_slot [Flowbite::Dropdown::Item] items The items of the
  #   dropdown menu.
  # @viewcomponent_slot trigger The element showing and hiding the menu.
  #   Defaults to a button showing the label. Render it using
  #   {#trigger_options}, or {#default_trigger_options} for a customized
  #   button.
  #
  # @see https://flowbite.com/docs/components/dropdowns/
  # @lookbook_embed DropdownPreview
  class Dropdown < ViewComponent::Base
    renders_many :items
    renders_one :trigger

    # The behaviors supported by this component besides `:none`.
    BEHAVIORS = [:stimulus].freeze

    # The placements of the menu relative to the trigger. `start` and `end`
    # align the menu with the start or end edge of the trigger.
    PLACEMENTS = [
      :bottom, :bottom_start, :bottom_end,
      :top, :top_start, :top_end,
      :left, :left_start, :left_end,
      :right, :right_start, :right_end
    ].freeze

    # The identifier of the Stimulus controller used with
    # `behavior: :stimulus`.
    STIMULUS_CONTROLLER = "flowbite--dropdown"

    class << self
      def menu_classes
        ["z-10", "hidden", "bg-neutral-primary-medium", "border", "border-default-medium", "rounded-base", "shadow-lg", "w-44"]
      end

      # Returns HTML options for an element that shows, hides, or toggles
      # the menu of a dropdown rendered with `behavior: :stimulus` when
      # clicked.
      #
      # The button of the dropdown uses these to toggle the menu.
      #
      # @example
      #   <%= render(Flowbite::Button.new(**Flowbite::Dropdown.trigger_options("user-menu", action: :show))) { "Show menu" } %>
      #
      # @param action [Symbol] What to do with the menu (`:hide`, `:show`,
      #   `:toggle`).
      # @param id [String] The id of the dropdown.
      # @return [Hash] HTML options with the data attributes for the
      #   `flowbite--dropdown-trigger` Stimulus controller. Toggling triggers
      #   also get `aria-expanded`, which the `flowbite--dropdown` controller
      #   updates when showing and hiding the menu.
      def trigger_options(id, action: :toggle)
        options = Flowbite::Behavior.trigger_options(action: action, controller: STIMULUS_CONTROLLER, id: id)
        return options unless action == :toggle

        options.deep_merge(aria: {expanded: false})
      end
    end

    attr_reader :behavior, :id, :label, :placement

    # @param behavior [Symbol, nil] The client-side behavior to render markup
    #   for (`:none`, `:stimulus`). Use `:stimulus` to show and hide the menu
    #   using the Stimulus controllers installed by
    #   `bin/rails generate flowbite_components:behavior dropdown`. Defaults
    #   to `Flowbite::Components.default_behavior`. See {Flowbite::Behavior}.
    # @param button_options [Hash] Additional options passed to the default
    #   trigger {Flowbite::Button}, such as `style` or `size`. To add CSS
    #   classes to it, render the button in the `trigger` slot using
    #   {#default_trigger_options}.
    # @param class [Array<String>] Additional CSS classes for the dropdown menu.
    # @param id [String] A unique id for the dropdown, used to associate the
    #   trigger button with the menu.
    # @param label [String] The text shown on the default trigger button.
    #   Required for the default button, unless it's given `aria-label` or
    #   `aria-labelledby`. Not needed when using the `trigger` slot.
    # @param placement [Symbol, nil] Where to show the menu relative to the
    #   trigger, ie `:bottom_start` to align it with the start edge of the
    #   trigger. See PLACEMENTS. Defaults to below the trigger, centered.
    def initialize(id:, label: nil, behavior: nil, class: nil, placement: nil, **button_options)
      @behavior = Flowbite::Behavior.resolve(behavior, supported: BEHAVIORS)
      @id = id
      @label = label
      @placement = placement&.to_sym
      if @placement && !PLACEMENTS.include?(@placement)
        raise ArgumentError, "Unsupported placement #{placement.inspect}, expected one of #{PLACEMENTS.inspect}"
      end
      @class = Array.wrap(binding.local_variable_get(:class))
      @button_options = button_options
    end

    # Returns the options for the default trigger {Flowbite::Button}. Use
    # these to render a customized button in the `trigger` slot.
    #
    # @example
    #   <%= render(Flowbite::Button.new(**dropdown.default_trigger_options(class: "uppercase"))) { "Open" } %>
    #
    # @param options [Hash] Additional options for the button, overriding
    #   those given when creating the dropdown. CSS classes are added to the
    #   default ones.
    # @return [Hash] The options for the button, which doesn't submit
    #   surrounding forms, unless given another `type`.
    def default_trigger_options(options = {})
      result = {type: "button"}.merge(@button_options.symbolize_keys).merge(options.symbolize_keys)
      result[:class] = default_trigger_classes + Array.wrap(result[:class])
      trigger_options(result)
    end

    # @return [Hash] The HTML options for the menu element.
    def menu_options
      result = {class: menu_classes, id: id}
      return result unless stimulus?

      result = Flowbite::Behavior.merge_data_tokens(result, controller: STIMULUS_CONTROLLER)
      result[:data][:"#{STIMULUS_CONTROLLER}-placement-value"] = placement_value if placement
      result
    end

    def stimulus?
      behavior == :stimulus
    end

    # Returns HTML options for the element in the `trigger` slot, making it
    # show and hide the menu using the behavior of the dropdown, and
    # labelling the menu.
    #
    # @example
    #   <%= tag.button(**dropdown.trigger_options(class: "rounded-full", type: "button")) { "Open" } %>
    #
    # @param options [Hash] Additional HTML options for the element. Data
    #   attributes are merged with those needed by the behavior, which also
    #   sets the ARIA attributes it needs. The id of the element is always
    #   `<id>-button`, as the menu is labelled by it.
    # @return [Hash] The HTML options for the trigger element.
    def trigger_options(options = {})
      result = {id: button_id}.merge(normalize_options(options).except(:id))
      unless stimulus?
        result[:"data-dropdown-toggle"] = id
        result[:"data-dropdown-placement"] = placement_value if placement
        return result
      end

      trigger = self.class.trigger_options(id)
      result = result.deep_merge(aria: trigger[:aria])
      Flowbite::Behavior.merge_data_tokens(result, **trigger[:data])
    end

    protected

    # @return [Flowbite::Button] The trigger rendered when the `trigger` slot
    #   isn't given: a button showing the label and a chevron.
    # @raise [ArgumentError] If the button would have no accessible name, as
    #   neither a label nor `aria-label` or `aria-labelledby` is given.
    def default_trigger
      options = default_trigger_options
      unless label.present? || options.fetch(:aria, {}).values_at(:label, :labelledby).any?(&:present?)
        raise ArgumentError, "#{self.class.name} needs a label for its default trigger button. Pass label:, aria: {label: ...}, or use the trigger slot."
      end

      Flowbite::Button.new(**options).with_content(default_trigger_content)
    end

    def default_trigger_classes
      ["inline-flex", "items-center", "justify-center"]
    end

    def default_trigger_content
      safe_join([label, render(Flowbite::Dropdown::ChevronIcon.new)], " ")
    end

    private

    # @return [String] The placement as named by Floating UI and Popper, ie
    #   "bottom-start".
    def placement_value
      placement.to_s.tr("_", "-")
    end

    def button_id
      "#{id}-button"
    end

    # Symbolizes the keys of options and moves flat ARIA attributes, like
    # "aria-expanded", into the aria hash, so the attributes set by the
    # behavior replace them instead of being rendered twice.
    def normalize_options(options)
      options = options.to_h.deep_symbolize_keys
      aria_keys = options.keys.select { |key| key.start_with?("aria-") }
      return options if aria_keys.empty?

      aria = aria_keys.to_h { |key| [key.to_s.delete_prefix("aria-").to_sym, options.delete(key)] }
      options.merge(aria: aria.merge(options[:aria] || {}))
    end

    def menu_classes
      self.class.menu_classes + @class
    end
  end
end
