require "test_helper"

class Flowbite::DropdownTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_component_rendered
    assert_selector("button", text: "Dropdown button")
    assert_selector("div#user-menu")
  end

  def test_renders_button_and_menu_without_wrapper
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_equal ["button", "div"], Nokogiri::HTML5.fragment(rendered_content).element_children.map(&:name)
  end

  def test_renders_button_with_flowbite_markup
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("button#user-menu-button.inline-flex.items-center.justify-center.bg-brand", text: "Dropdown button")
    assert_selector("button#user-menu-button > svg")
    assert_no_selector("button span")
  end

  def test_renders_button_and_menu_without_wrapper_with_stimulus_behavior
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button"))

    assert_equal ["button", "div"], Nokogiri::HTML5.fragment(rendered_content).element_children.map(&:name)
  end

  def test_renders_button_with_dropdown_toggle_attribute
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("button#user-menu-button[data-dropdown-toggle='user-menu']")
  end

  def test_renders_menu_labelled_by_button
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("ul[aria-labelledby='user-menu-button']")
  end

  def test_renders_menu_with_flowbite_classes
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("div#user-menu.bg-neutral-primary-medium.border.border-default-medium.rounded-base.shadow-lg.w-44")
    assert_selector("div#user-menu ul.p-2.text-sm.text-body.font-medium")
  end

  def test_renders_menu_hidden_by_default
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("div#user-menu.hidden")
  end

  def test_renders_button_that_does_not_submit_forms
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_selector("button#user-menu-button[type='button']")
  end

  def test_passes_button_type_to_trigger_button
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", type: "submit"))

    assert_selector("button#user-menu-button[type='submit']")
  end

  def test_passes_button_options_to_trigger_button
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", style: :secondary))

    assert_selector("button.bg-neutral-secondary-medium")
  end

  def test_renders_with_additional_menu_classes
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", class: ["custom-class"]))

    assert_selector("div#user-menu.custom-class")
  end

  def test_renders_button_with_additional_classes_in_trigger_slot
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", style: :secondary)) do |dropdown|
      dropdown.with_trigger do
        vc_test_controller.view_context.render(Flowbite::Button.new(**dropdown.default_trigger_options(class: "uppercase")).with_content("Open"))
      end
    end

    assert_selector("button#user-menu-button.inline-flex.uppercase.bg-neutral-secondary-medium[type='button'][aria-expanded='false'][data-controller='flowbite--dropdown-trigger']", text: "Open")
    assert_no_selector("div#user-menu.uppercase")
  end

  def test_default_trigger_options_override_button_options
    dropdown = Flowbite::Dropdown.new(id: "user-menu", style: :secondary, type: "submit")
    options = dropdown.default_trigger_options("type" => "reset", :style => :default)

    assert_equal "reset", options[:type]
    assert_equal :default, options[:style]
    assert_equal "user-menu", options[:"data-dropdown-toggle"]
  end

  def test_raises_without_label_for_default_trigger
    error = assert_raises(ArgumentError) do
      render_inline(Flowbite::Dropdown.new(id: "user-menu"))
    end

    assert_match "label", error.message
  end

  def test_raises_with_blank_label_for_default_trigger
    assert_raises(ArgumentError) do
      render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: " "))
    end
  end

  def test_renders_default_trigger_with_aria_label_instead_of_label
    render_inline(Flowbite::Dropdown.new(id: "user-menu", aria: {label: "Options"}))

    assert_selector("button#user-menu-button[aria-label='Options']")
  end

  def test_renders_default_trigger_with_flat_aria_labelledby_instead_of_label
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", **{"aria-labelledby" => "heading"}))

    assert_selector("button#user-menu-button[aria-labelledby='heading'][aria-controls='user-menu']")
  end

  def test_renders_custom_trigger_without_label
    render_inline(Flowbite::Dropdown.new(id: "user-menu")) do |dropdown|
      dropdown.with_trigger { "<a href='#' id='custom'>Open</a>".html_safe }
    end

    assert_selector("a#custom")
  end

  def test_renders_items
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button")) do |dropdown|
      dropdown.with_item { "<li><a href='/dashboard'>Dashboard</a></li>".html_safe }
      dropdown.with_item { "<li><a href='/settings'>Settings</a></li>".html_safe }
    end

    assert_selector("li a[href='/dashboard']", text: "Dashboard")
    assert_selector("li a[href='/settings']", text: "Settings")
  end

  def test_renders_collapsed_trigger_with_stimulus_behavior
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button"))

    assert_selector("button#user-menu-button[aria-controls='user-menu'][aria-expanded='false']")
  end

  def test_renders_no_aria_expanded_without_behavior
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_no_selector("[aria-expanded]")
  end

  def test_renders_no_behavior_by_default
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button"))

    assert_no_selector("[data-controller]")
    assert_no_selector("[data-action]")
  end

  def test_renders_stimulus_behavior
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button"))

    assert_selector("div#user-menu.hidden[data-controller='flowbite--dropdown']")
    assert_selector("button#user-menu-button[aria-controls='user-menu'][data-controller='flowbite--dropdown-trigger'][data-action='click->flowbite--dropdown-trigger#toggle:prevent'][data-flowbite--dropdown-trigger-flowbite--dropdown-outlet='#user-menu']")
    assert_no_selector("[data-dropdown-toggle]")
  end

  def test_stimulus_behavior_keeps_custom_button_data_attributes
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, data: {controller: "analytics", action: "analytics#track"}, id: "user-menu", label: "Dropdown button"))

    assert_selector("button[data-controller='analytics flowbite--dropdown-trigger'][data-action='analytics#track click->flowbite--dropdown-trigger#toggle:prevent']")
  end

  def test_raises_on_unsupported_behavior
    assert_raises(ArgumentError) do
      render_inline(Flowbite::Dropdown.new(behavior: :native, id: "user-menu", label: "Dropdown button"))
    end
  end

  def test_renders_custom_trigger
    render_inline(Flowbite::Dropdown.new(id: "user-menu")) do |dropdown|
      dropdown.with_trigger { "<a href='#' id='custom'>Open</a>".html_safe }
    end

    assert_selector("a#custom", text: "Open")
    assert_no_selector("button")
  end

  def test_instance_trigger_options_without_behavior
    dropdown = Flowbite::Dropdown.new(id: "user-menu")

    assert_equal({id: "user-menu-button", class: "rounded-full", "data-dropdown-toggle": "user-menu"}, dropdown.trigger_options(class: "rounded-full"))
  end

  def test_instance_trigger_options_keeps_id_labelling_menu
    dropdown = Flowbite::Dropdown.new(id: "user-menu")

    assert_equal "user-menu-button", dropdown.trigger_options(id: "custom")[:id]
    assert_equal "user-menu-button", dropdown.trigger_options("id" => "custom")[:id]
    refute dropdown.trigger_options("id" => "custom").key?("id")
  end

  def test_renders_button_labelling_menu_when_given_another_id
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", **{"id" => "custom"}))

    assert_selector("button#user-menu-button")
    assert_no_selector("#custom")
  end

  def test_instance_trigger_options_with_stimulus_behavior
    dropdown = Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu")
    options = dropdown.trigger_options(data: {controller: "analytics"})

    assert_equal "user-menu-button", options[:id]
    assert_equal({controls: "user-menu", expanded: false}, options[:aria])
    assert_equal "analytics flowbite--dropdown-trigger", options[:data][:controller]
    assert_equal "click->flowbite--dropdown-trigger#toggle:prevent", options[:data][:action]
  end

  def test_renders_button_with_type_given_as_string
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", **{"type" => "submit"}))

    assert_selector("button#user-menu-button[type='submit']")
  end

  def test_instance_trigger_options_with_string_keys
    dropdown = Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu")
    options = dropdown.trigger_options("aria-expanded" => true, "aria" => {"label" => "Menu"}, "type" => "button")

    assert_equal({type: "button"}, options.slice(:type, "type"))
    assert_equal({controls: "user-menu", expanded: false, label: "Menu"}, options[:aria])
    assert_nil options["aria-expanded"]
    assert_nil options[:"aria-expanded"]
  end

  def test_renders_no_placement_by_default
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button"))

    assert_no_selector("[data-flowbite--dropdown-placement-value]")
    assert_no_selector("[data-dropdown-placement]")
  end

  def test_renders_placement_for_flowbite_js
    render_inline(Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", placement: :bottom_end))

    assert_selector("button[data-dropdown-toggle='user-menu'][data-dropdown-placement='bottom-end']")
  end

  def test_renders_placement_with_stimulus_behavior
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button", placement: :bottom_start))

    assert_selector("div#user-menu[data-flowbite--dropdown-placement-value='bottom-start']")
    assert_no_selector("[data-dropdown-placement]")
  end

  def test_accepts_placement_as_string
    render_inline(Flowbite::Dropdown.new(behavior: :stimulus, id: "user-menu", label: "Dropdown button", placement: "top_end"))

    assert_selector("div#user-menu[data-flowbite--dropdown-placement-value='top-end']")
  end

  def test_raises_on_unsupported_placement
    assert_raises(ArgumentError) do
      Flowbite::Dropdown.new(id: "user-menu", label: "Dropdown button", placement: :middle)
    end
  end

  def test_trigger_options
    options = Flowbite::Dropdown.trigger_options("user-menu", action: :show)

    assert_equal({controls: "user-menu"}, options[:aria])
    assert_equal "click->flowbite--dropdown-trigger#show:prevent", options[:data][:action]
    assert_equal "#user-menu", options[:data][:"flowbite--dropdown-trigger-flowbite--dropdown-outlet"]
  end

  def test_trigger_options_for_toggle
    options = Flowbite::Dropdown.trigger_options("user-menu")

    assert_equal({controls: "user-menu", expanded: false}, options[:aria])
    assert_equal "click->flowbite--dropdown-trigger#toggle:prevent", options[:data][:action]
  end

  def test_trigger_options_for_hide
    options = Flowbite::Dropdown.trigger_options("user-menu", action: :hide)

    assert_equal({controls: "user-menu"}, options[:aria])
  end
end

class Flowbite::Dropdown::ItemTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" }

    assert_component_rendered
    assert_selector("li a[href='/dashboard']", text: "Dashboard")
  end

  def test_renders_with_flowbite_classes
    render_inline(Flowbite::Dropdown::Item.new(href: "/dashboard")) { "Dashboard" }

    assert_selector("a.inline-flex.items-center.w-full.p-2.rounded.hover\\:bg-neutral-tertiary-medium")
  end

  def test_renders_as_button_without_href
    render_inline(Flowbite::Dropdown::Item.new) { "Sign out" }

    assert_selector("li button[type='button']", text: "Sign out")
    assert_no_selector("a")
  end

  def test_renders_with_additional_classes
    render_inline(Flowbite::Dropdown::Item.new(href: "/dashboard", class: ["custom-class"])) { "Dashboard" }

    assert_selector("a.custom-class")
  end

  def test_renders_with_custom_html_options
    render_inline(Flowbite::Dropdown::Item.new(href: "/dashboard", id: "my-item")) { "Dashboard" }

    assert_selector("a#my-item")
  end
end

class Flowbite::Dropdown::ChevronIconTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Dropdown::ChevronIcon.new)

    assert_component_rendered
    assert_selector("svg[aria-hidden='true']")
  end
end
