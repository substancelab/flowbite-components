require "test_helper"

require "support/models"

class Flowbite::Input::ToggleTest < Minitest::Test
  include ViewComponent::TestHelpers

  def setup
    @user = User.new(name: "John Doe", subscribed: true)
    @view_context = ActionController::Base.new.view_context
    @form = ActionView::Helpers::FormBuilder.new(:user, @user, @view_context, {})
  end

  def test_renders_a_visually_hidden_checkbox
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("input[type='checkbox'][name='user[subscribed]'][value='1'].sr-only.peer")
  end

  def test_renders_the_switch_after_the_checkbox
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("input[type='checkbox'] + div.relative.rounded-full.bg-neutral-quaternary.peer-checked\\:bg-brand.w-9.h-5")
  end

  def test_renders_checked_when_true
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("input[type='checkbox'][checked]")
  end

  def test_renders_unchecked_when_false
    @user.subscribed = false
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed))

    refute_selector("input[checked]")
  end

  def test_renders_a_hidden_input_for_the_unchecked_case
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, unchecked_value: "off"))

    assert_selector("input[type='hidden'][name='user[subscribed]'][value='off']", visible: false)
  end

  def test_sets_value
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, value: "yes"))

    assert_selector("input[type='checkbox'][value='yes']")
  end

  def test_renders_in_disabled_state
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, disabled: true))

    assert_selector("input[type='checkbox'][disabled]")
    assert_selector("div.bg-neutral-tertiary")
  end

  def test_renders_in_error_state
    @user.errors.add(:subscribed, :invalid)
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed))

    assert_selector("div.bg-danger-soft.peer-checked\\:bg-danger")
  end

  def test_renders_large_size
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, size: :lg))

    assert_selector("div.w-11.h-6.after\\:w-5.after\\:h-5")
  end

  def test_adds_class_attribute_to_the_switch
    render_inline(Flowbite::Input::Toggle.new(class: "custom-class", form: @form, attribute: :subscribed))

    assert_selector("div.bg-neutral-quaternary.custom-class")
    refute_selector("input.custom-class")
  end

  def test_keeps_required_checkbox_classes_when_options_has_class
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, options: {class: "custom-class"}))

    assert_selector("input[type='checkbox'].sr-only.peer.custom-class")
  end

  def test_adds_options_to_the_checkbox
    render_inline(Flowbite::Input::Toggle.new(form: @form, attribute: :subscribed, options: {"data-controller": "toggle"}))

    assert_selector("input[type='checkbox'][data-controller='toggle']")
  end
end
