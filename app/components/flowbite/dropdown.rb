# frozen_string_literal: true

module Flowbite
  # Renders a dropdown menu triggered by a button.
  #
  # The button is a {Flowbite::Button} showing the label. Use the `trigger`
  # slot to render another element, like an avatar or an icon, instead.
  #
  # By default the dropdown renders Flowbite's markup, with the menu hidden
  # and a `data-dropdown-toggle` attribute on the button, and leaves showing
  # and hiding the menu up to you, ie by loading flowbite.js.
  #
  # With `behavior: :stimulus` the menu is shown and hidden like flowbite.js
  # does, using the `flowbite--dropdown` and `flowbite--dropdown-trigger`
  # Stimulus controllers, which you install using
  #
  # ```sh
  # bin/rails generate flowbite_components:behavior dropdown
  # ```
  #
  # The button toggles the menu, and elements outside the dropdown show,
  # hide, or toggle it using the data attributes from
  # `Dropdown.trigger_options`. The menu is also hidden by clicking outside of
  # it.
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
  # @viewcomponent_slot trigger The element showing and hiding the menu,
  #   rendered instead of the default button. Render it using
  #   {#trigger_options}.
  #
  # @see https://flowbite.com/docs/components/dropdowns/
  # @lookbook_embed DropdownPreview
  class Dropdown < ViewComponent::Base
    renders_many :items
    renders_one :trigger

    # The behaviors supported by this component besides `:none`.
    BEHAVIORS = [:stimulus].freeze

    # The classes positioning the menu below the button with
    # `behavior: :stimulus`, like flowbite.js does using Popper.
    STIMULUS_MENU_CLASSES = ["absolute", "top-full", "left-1/2", "-translate-x-1/2", "mt-2.5"].freeze

    # The identifier of the Stimulus controller used with
    # `behavior: :stimulus`.
    STIMULUS_CONTROLLER = "flowbite--dropdown"

    class << self
      def menu_classes
        ["z-10", "hidden", "bg-neutral-primary-soft", "divide-y", "divide-default", "rounded-base", "shadow-lg", "w-44"]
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
      #   `flowbite--dropdown-trigger` Stimulus controller.
      def trigger_options(id, action: :toggle)
        Flowbite::Behavior.trigger_options(action: action, controller: STIMULUS_CONTROLLER, id: id)
      end
    end

    attr_reader :behavior, :id, :label

    # @param behavior [Symbol, nil] The client-side behavior to render markup
    #   for (`:none`, `:stimulus`). Use `:stimulus` to show and hide the menu
    #   using the Stimulus controllers installed by
    #   `bin/rails generate flowbite_components:behavior dropdown`. Defaults
    #   to `Flowbite::Components.default_behavior`. See {Flowbite::Behavior}.
    # @param button_options [Hash] Additional options passed to the default
    #   trigger {Flowbite::Button}, such as `style` or `size`.
    # @param class [Array<String>] Additional CSS classes for the dropdown menu.
    # @param id [String] A unique id for the dropdown, used to associate the
    #   trigger button with the menu.
    # @param label [String] The text shown on the default trigger button.
    #   Not needed when using the `trigger` slot.
    def initialize(id:, label: nil, behavior: nil, class: nil, **button_options)
      @behavior = Flowbite::Behavior.resolve(behavior, supported: BEHAVIORS)
      @id = id
      @label = label
      @class = Array.wrap(binding.local_variable_get(:class))
      @button_options = button_options
    end

    # @return [Hash] The options for the default trigger {Flowbite::Button}.
    def button_options
      trigger_options(@button_options)
    end

    # @return [Hash] The HTML options for the menu element.
    def menu_options
      result = {class: menu_classes, id: id}
      return result unless stimulus?

      result[:class] += STIMULUS_MENU_CLASSES
      Flowbite::Behavior.merge_data_tokens(result, controller: STIMULUS_CONTROLLER)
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
    #   attributes are merged with those needed by the behavior.
    # @return [Hash] The HTML options for the trigger element.
    def trigger_options(options = {})
      result = {id: button_id}.merge(options)
      return result.merge("data-dropdown-toggle": id) unless stimulus?

      trigger = self.class.trigger_options(id)
      result = result.deep_merge(aria: trigger[:aria])
      Flowbite::Behavior.merge_data_tokens(result, **trigger[:data])
    end

    private

    def button_id
      "#{id}-button"
    end

    def menu_classes
      self.class.menu_classes + @class
    end
  end
end
