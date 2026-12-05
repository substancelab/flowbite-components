# frozen_string_literal: true

class DropdownPreview < Lookbook::Preview
  include RenderToString

  # Shows and hides the menu using `behavior: :stimulus`.
  #
  # @display classes min-h-[240px]
  def example
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "example-dropdown", label: "Dropdown button")) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Dashboard")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Settings")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Earnings")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Sign out")) }
    end
  end

  # @!group Button styles
  #
  # The trigger button accepts the same style options as {Flowbite::Button}.
  #
  # @display classes flex items-center space-x-4

  def default
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "default-dropdown", label: "Default")) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Dashboard")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Settings")) }
    end
  end

  def secondary
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "secondary-dropdown", label: "Secondary", style: :secondary)) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Dashboard")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Settings")) }
    end
  end

  # @!endgroup

  # Use the trigger slot to customize the button, ie to add CSS classes.
  # Render a {Flowbite::Button} using `dropdown.default_trigger_options`.
  #
  # @display classes min-h-[200px]
  def custom_button
    render_with_template(template: "dropdown_preview/custom_button")
  end

  # Use the trigger slot to show and hide the menu using another element than
  # a button, like an avatar. Render the element using
  # `dropdown.trigger_options`.
  #
  # @display classes min-h-[200px]
  def custom_trigger
    render_with_template(template: "dropdown_preview/custom_trigger")
  end

  # @!group Placement
  #
  # Use `placement` to show the menu somewhere else than centered below the
  # trigger. `start` and `end` align the menu with the start or end edge of
  # the trigger.
  #
  # @display classes flex items-start justify-center space-x-4 w-full min-h-[200px]

  def bottom_start
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "bottom-start-dropdown", label: "Bottom start", placement: :bottom_start)) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Dashboard")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Settings")) }
    end
  end

  def bottom_end
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "bottom-end-dropdown", label: "Bottom end", placement: :bottom_end)) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Dashboard")) }
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new(href: "#").with_content("Settings")) }
    end
  end

  # @!endgroup

  # @!group Button items
  #
  # Omit `href` on an item to render it as a button instead of a link. This is
  # useful for items that submit a form or trigger a JavaScript action.
  #
  # @display classes flex items-center space-x-4

  def with_button_items
    render(Flowbite::Dropdown.new(behavior: :stimulus, id: "button-items-dropdown", label: "Dropdown button")) do |dropdown|
      dropdown.with_item { render_to_string(Flowbite::Dropdown::Item.new.with_content("Sign out")) }
    end
  end

  # @!endgroup
end
