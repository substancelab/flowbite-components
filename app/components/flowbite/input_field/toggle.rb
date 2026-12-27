# frozen_string_literal: true

module Flowbite
  class InputField
    # A toggle switch with its label, and optionally a hint and validation
    # errors.
    #
    # The label element wraps the entire toggle, making the switch clickable,
    # as prescribed by Flowbite. The label has no `for` attribute; wrapping the
    # input is enough to associate the two, and it keeps the toggle working
    # even if another element on the page has the same id.
    #
    # @see https://flowbite.com/docs/forms/toggle/
    #
    # @example Usage
    #   <%= render(
    #     Flowbite::InputField::Toggle.new(
    #       attribute: :subscribed,
    #       form: form,
    #       label: {content: "Subscribe to newsletter"}
    #     )
    #   ) %>
    #
    # @lookbook_embed TogglePreview
    class Toggle < InputField
      # @param size [Symbol] The size of the toggle. Can be one of `:default`
      #   or `:lg`.
      #
      # See {Flowbite::InputField#initialize} for the remaining arguments. The
      # `label` options are applied to the label element wrapping the toggle,
      # while `label[:content]` is the text displayed next to the switch.
      def initialize(attribute:, form:, class: nil, disabled: false, hint: nil, input: {}, label: {}, options: {}, size: :default)
        super
      end

      def input_component
        ::Flowbite::Input::Toggle
      end

      protected

      def default_container_classes
        if hint?
          ["inline-flex", "cursor-pointer"]
        else
          ["inline-flex", "items-center", "cursor-pointer"]
        end
      end

      # Returns the text to display next to the switch. The label element
      # itself wraps the entire toggle.
      def default_label
        default_label_content || default_label_translation
      end

      def default_hint_options
        return {} unless @hint

        {
          class: hint_classes,
          id: id_for_hint_element
        }.merge(@hint[:options] || {})
      end

      # Returns the HTML attributes for the label element wrapping the toggle.
      def container_options
        options = @options.merge(class: classes.join(" "))
        options.merge(@label[:options] || {})
      end

      def label_text_classes
        color = if disabled?
          "text-fg-disabled"
        elsif errors.any?
          "text-fg-danger-strong"
        else
          "text-heading"
        end

        ["select-none", "text-sm", "font-medium", color]
      end

      private

      def default_input_arguments
        args = super
        args[:unchecked_value] = @input[:unchecked_value] if @input.key?(:unchecked_value)
        args[:value] = @input[:value] if @input.key?(:value)
        args
      end

      # Returns the same text Rails' `label` form helper would use for the
      # attribute.
      def default_label_translation
        ActionView::Helpers::Tags::Translator.new(
          @object, @form.object_name.to_s, @attribute.to_s, scope: "helpers.label"
        ).translate || @attribute.to_s.humanize
      end

      def hint_classes
        if disabled?
          "text-sm font-normal text-fg-disabled"
        else
          "text-sm font-normal text-body"
        end
      end
    end
  end
end
