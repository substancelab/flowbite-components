require "test_helper"

class Flowbite::ToastTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Toast.new(message: "Test message"))

    assert_component_rendered
    assert_selector("div[role='alert']", text: "Test message")
  end

  def test_renders_message
    render_inline(Flowbite::Toast.new(message: "Hello, World!"))

    assert_selector("div", text: "Hello, World!")
  end

  def test_renders_with_default_classes
    render_inline(Flowbite::Toast.new(message: "Test"))

    assert_selector("div.flex.items-center.w-full.max-w-xs.p-4")
  end

  def test_renders_with_additional_classes
    render_inline(Flowbite::Toast.new(message: "Test", class: ["custom-class", "another-class"]))

    assert_selector("div.custom-class.another-class")
  end

  def test_renders_dismissible_button_by_default
    render_inline(Flowbite::Toast.new(message: "Test"))

    assert_selector("button[type='button'][aria-label='Close']")
  end

  def test_renders_without_dismissible_button
    render_inline(Flowbite::Toast.new(message: "Test", dismissible: false))

    assert_no_selector("button[type='button'][aria-label='Close']")
  end

  def test_passes_button_options_to_default_button
    render_inline(Flowbite::Toast.new(message: "Test", button: {options: {data: {action: "toast#dismiss"}}}))

    assert_selector("button.ms-auto[type='button'][aria-label='Close'][data-action='toast#dismiss']")
  end

  def test_renders_button_slot
    render_inline(Flowbite::Toast.new(message: "Test")) do |toast|
      toast.with_button { "<button id='custom-close'>Dismiss</button>".html_safe }
    end

    assert_selector("button#custom-close", text: "Dismiss")
    assert_no_selector("button[aria-label='Close']")
  end

  def test_renders_no_button_slot_when_not_dismissible
    render_inline(Flowbite::Toast.new(message: "Test", dismissible: false)) do |toast|
      toast.with_button { "<button id='custom-close'>Dismiss</button>".html_safe }
    end

    assert_no_selector("button#custom-close")
  end

  def test_renders_with_custom_html_options
    render_inline(Flowbite::Toast.new(message: "Test", id: "my-toast", "data-controller": "toast"))

    assert_selector("div[id='my-toast'][data-controller='toast']")
  end

  def test_renders_no_behavior_by_default
    render_inline(Flowbite::Toast.new(message: "Test"))

    assert_no_selector("[data-controller]")
    assert_no_selector("[data-action]")
  end

  def test_renders_stimulus_behavior
    render_inline(Flowbite::Toast.new(behavior: :stimulus, message: "Test"))

    assert_selector("div[role='alert'][data-controller='flowbite--toast']")
    assert_selector("button[aria-label='Close'][data-action='flowbite--toast#dismiss']")
  end

  def test_stimulus_behavior_merges_flat_data_attributes
    render_inline(Flowbite::Toast.new(
      behavior: :stimulus,
      button: {options: {"data-action": "analytics#track"}},
      "data-controller": "analytics",
      message: "Test"
    ))

    assert_selector("div[role='alert'][data-controller='analytics flowbite--toast']")
    assert_selector("button[aria-label='Close'][data-action='analytics#track flowbite--toast#dismiss']")
    assert_equal 1, page.native.to_html.scan("data-controller=").size
  end

  def test_stimulus_behavior_keeps_custom_data_attributes
    render_inline(Flowbite::Toast.new(
      behavior: :stimulus,
      button: {options: {data: {action: "analytics#track"}}},
      data: {controller: "analytics", "analytics-event-value": "toast"},
      message: "Test"
    ))

    assert_selector("div[data-controller='analytics flowbite--toast'][data-analytics-event-value='toast']")
    assert_selector("button[data-action='analytics#track flowbite--toast#dismiss']")
  end

  def test_uses_default_behavior
    Flowbite::Components.default_behavior = :stimulus
    render_inline(Flowbite::Toast.new(message: "Test"))

    assert_selector("div[data-controller='flowbite--toast']")
  ensure
    Flowbite::Components.default_behavior = :none
  end

  def test_raises_on_unsupported_behavior
    assert_raises(ArgumentError) do
      render_inline(Flowbite::Toast.new(behavior: :native, message: "Test"))
    end
  end

  def test_renders_default_style_icon
    render_inline(Flowbite::Toast.new(message: "Test", style: :default))

    assert_selector("div.text-fg-brand.bg-brand-softer")
  end

  def test_renders_success_style_icon
    render_inline(Flowbite::Toast.new(message: "Test", style: :success))

    assert_selector("div.text-fg-success.bg-success-soft")
  end

  def test_renders_danger_style_icon
    render_inline(Flowbite::Toast.new(message: "Test", style: :danger))

    assert_selector("div.text-fg-danger.bg-danger-soft")
  end

  def test_renders_warning_style_icon
    render_inline(Flowbite::Toast.new(message: "Test", style: :warning))

    assert_selector("div.text-fg-warning.bg-warning-soft")
  end
end

class Flowbite::Toast::CloseButtonTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Toast::CloseButton.new)

    assert_component_rendered
    assert_selector("button[type='button'][aria-label='Close'] svg[aria-hidden='true']")
  end

  def test_renders_with_default_classes
    render_inline(Flowbite::Toast::CloseButton.new)

    assert_selector("button.ms-auto.flex.items-center.justify-center.h-8.w-8")
  end

  def test_renders_with_custom_html_options
    render_inline(Flowbite::Toast::CloseButton.new(aria: {label: "Luk"}, data: {action: "toast#dismiss"}))

    assert_selector("button[aria-label='Luk'][data-action='toast#dismiss']")
  end

  def test_replaces_default_classes_with_custom_classes
    render_inline(Flowbite::Toast::CloseButton.new(class: ["custom-class"]))

    assert_selector("button.custom-class")
    assert_no_selector("button.ms-auto")
  end
end

class Flowbite::Toast::IconTest < Minitest::Test
  include ViewComponent::TestHelpers

  def test_render_component
    render_inline(Flowbite::Toast::Icon.new)

    assert_component_rendered
    assert_selector("svg")
  end

  def test_renders_default_style
    render_inline(Flowbite::Toast::Icon.new(style: :default))

    assert_selector("div.text-fg-brand.bg-brand-softer")
  end

  def test_renders_success_style
    render_inline(Flowbite::Toast::Icon.new(style: :success))

    assert_selector("div.text-fg-success.bg-success-soft")
  end

  def test_renders_danger_style
    render_inline(Flowbite::Toast::Icon.new(style: :danger))

    assert_selector("div.text-fg-danger.bg-danger-soft")
  end

  def test_renders_warning_style
    render_inline(Flowbite::Toast::Icon.new(style: :warning))

    assert_selector("div.text-fg-warning.bg-warning-soft")
  end

  def test_renders_svg_with_proper_attributes
    render_inline(Flowbite::Toast::Icon.new)

    assert_selector("svg[aria-hidden='true']")
    assert_selector("svg.w-5.h-5[fill='none']")
    assert_selector("path[stroke='currentColor'][stroke-width='2']")
  end

  def test_renders_icon_with_proper_classes
    render_inline(Flowbite::Toast::Icon.new)

    assert_selector("div.inline-flex.items-center.justify-center.shrink-0.w-7.h-7.rounded")
  end
end
