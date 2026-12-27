# frozen_string_literal: true

class TogglePreview < Lookbook::Preview
  include ActionView::Helpers::FormHelper

  # The toggle component can be used to receive a simple "yes" or "no" type of
  # answer from the user by choosing a single option from two options available
  # in multiple sizes, styles, and colors coded with the utility classes from
  # Tailwind CSS and with dark mode support.

  # @!group Toggle
  #
  # Get started with the default toggle component example as a checkbox element
  # to receive a true or false selection from the user.
  def toggle_example
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, label: {content: "Toggle me"}))
  end

  # Toggles are checked when the value of the attribute is truthy.
  def checked_state
    person.confirmation = true
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, label: {content: "Checked toggle"}))
  end

  # @!endgroup

  # @!group Disabled state
  #
  # Pass `disabled: true` to disallow the users from making any further
  # selections.

  def disabled_toggle
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, disabled: true, label: {content: "Disabled toggle"}))
  end

  def disabled_checked
    person.confirmation = true
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, disabled: true, label: {content: "Disabled checked"}))
  end

  # @!endgroup

  # @!group Sizes
  #
  # Get started with the default or large sizes of the toggle component based
  # on your needs.

  def base_toggle
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, label: {content: "Base toggle"}))
  end

  def large_toggle
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, label: {content: "Large toggle"}, size: :lg))
  end

  # @!endgroup

  # @!group Helper text
  #
  # Add a hint to show a description below the label.

  def toggle_with_helper_text
    render(Flowbite::InputField::Toggle.new(attribute: :confirmation, form: form, label: {content: "Weekly newsletter"}, hint: {content: "Get the latest news delivered to your inbox every week."}))
  end

  # @!endgroup

  private

  def form
    @builder ||= begin
      object = person
      object_name = "person"
      options = {}

      builder = ActionView::Base.default_form_builder
      builder.new(object_name, object, self, options)
    end
  end

  def person
    @person ||= Person.new
  end
end
