require "test_helper"

require "support/models"

class Flowbite::InputField::ToggleTest < Minitest::Test
  include ViewComponent::TestHelpers

  def setup
    @user = User.new(name: "John Doe", subscribed: true)
    @view_context = ActionController::Base.new.view_context
    @form = ActionView::Helpers::FormBuilder.new(:user, @user, @view_context, {})
  end

  def test_wraps_the_toggle_in_a_label
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("label.inline-flex.items-center.cursor-pointer > input[type='checkbox'][id='user_subscribed'].sr-only.peer")
    assert_selector("label > input[type='checkbox'] + div.rounded-full")
  end

  # A for attribute would point to the first element with that id, which
  # breaks the toggle when the same attribute is rendered more than once.
  def test_does_not_add_a_for_attribute_to_the_wrapping_label
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed))

    refute_selector("label[for]")
  end

  def test_renders_the_label_text_after_the_switch
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("label > div + span.select-none.ms-3.text-sm.font-medium.text-heading", text: "Subscribed")
  end

  def test_renders_specific_label_content
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, label: {content: "Toggle me"}))

    assert_selector("label span", text: "Toggle me")
  end

  def test_replaces_the_label_content_with_slot
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed)) do |component|
      component.with_label { "From the slot" }
    end

    assert_selector("label span", text: "From the slot")
  end

  def test_passes_label_options_to_the_label
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, label: {options: {title: "Toggle", class: "custom-class"}}))

    assert_selector("label.custom-class[title='Toggle']")
    refute_selector("label.cursor-pointer")
  end

  def test_adds_class_to_the_label
    render_inline(Flowbite::InputField::Toggle.new(class: "mb-5", form: @form, attribute: :subscribed))

    assert_selector("label.inline-flex.mb-5")
  end

  def test_keeps_required_checkbox_classes_when_input_options_has_class
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, input: {options: {class: "custom-class"}}))

    assert_selector("input[type='checkbox'].sr-only.peer.custom-class")
  end

  def test_renders_checked_when_true
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("input[type='checkbox'][checked]")
  end

  def test_renders_custom_values
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, input: {value: "yes", unchecked_value: "no"}))

    assert_selector("input[type='checkbox'][value='yes']")
    assert_selector("input[type='hidden'][value='no']", visible: false)
  end

  def test_renders_disabled
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, disabled: true))

    assert_selector("input[type='checkbox'][disabled]")
    assert_selector("div.bg-neutral-tertiary")
    assert_selector("span.text-fg-disabled")
  end

  def test_renders_large_size
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, size: :lg))

    assert_selector("div.w-11.h-6")
  end

  def test_renders_hint
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed, hint: {content: "Get weekly updates"}))

    assert_selector("label.inline-flex.cursor-pointer:not(.items-center) > div.ms-3 > p.font-medium.text-heading", text: "Subscribed")
    assert_selector("label > div.ms-3 > p#user_subscribed_hint.text-sm.text-body", text: "Get weekly updates")
    assert_selector("input[aria-describedby='user_subscribed_hint']")
  end

  def test_renders_errors
    @user.errors.add(:subscribed, :blank)
    render_inline(Flowbite::InputField::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("p.text-fg-danger-strong", text: "Subscribed")
    assert_selector("div.bg-danger-soft")
    assert_selector("p.text-red-600", text: "Can't be blank")
  end
end
