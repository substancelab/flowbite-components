# frozen_string_literal: true

module Flowbite
  class Input
    # The toggle component can be used to receive a simple "yes" or "no" type
    # of answer from the user by choosing a single option from two options.
    #
    # The toggle is a visually hidden checkbox followed by an element that
    # renders the switch. The switch reacts to the state of the checkbox using
    # Tailwind CSS' `peer` modifiers, so the two must be siblings. To make the
    # switch clickable, wrap it in a label element, or use
    # {Flowbite::InputField::Toggle} which does that for you.
    #
    # The `class` argument and the styles apply to the switch element. Use
    # `options` to pass HTML attributes to the checkbox element.
    #
    # @see https://flowbite.com/docs/forms/toggle/
    #
    # @example Usage
    #   <%= form.label(:subscribed, class: "inline-flex items-center cursor-pointer") do %>
    #     <%= render(Flowbite::Input::Toggle.new(attribute: :subscribed, form: form)) %>
    #   <% end %>
    class Toggle < Checkbox
      INPUT_CLASSES = ["sr-only", "peer"].freeze

      SIZES = {
        default: ["w-9", "h-5", "after:h-4", "after:w-4"],
        lg: ["w-11", "h-6", "after:h-5", "after:w-5"]
      }.freeze

      class << self
        def sizes
          SIZES
        end

        # rubocop:disable Layout/LineLength
        def styles
          shared = ["relative", "peer-focus:outline-none", "peer-focus:ring-4", "rounded-full", "peer", "peer-checked:after:translate-x-full", "rtl:peer-checked:after:-translate-x-full", "peer-checked:after:border-buffer", "after:content-['']", "after:absolute", "after:top-[2px]", "after:start-[2px]", "after:bg-white", "after:rounded-full", "after:transition-all"]

          Flowbite::Styles.from_hash(
            {
              default: {
                default: ["bg-neutral-quaternary", "peer-focus:ring-brand-medium", "peer-checked:bg-brand"] + shared,
                disabled: ["bg-neutral-tertiary", "peer-focus:ring-brand-medium", "peer-checked:bg-brand"] + shared,
                error: ["bg-danger-soft", "peer-focus:ring-danger-medium", "peer-checked:bg-danger"] + shared
              }
            }.freeze
          )
        end
        # rubocop:enable Layout/LineLength
      end

      # Returns the HTML for the checkbox element followed by the switch.
      def call
        safe_join([super, tag.div(class: classes)])
      end

      # Returns the options argument for the checkbox element.
      #
      # Unlike other inputs, a class given in `options` is added to the
      # checkbox's classes rather than replacing them, since the toggle doesn't
      # work without them.
      def input_options
        {
          disabled: disabled?
        }.merge(options).merge(
          class: INPUT_CLASSES + Array.wrap(options[:class])
        )
      end
    end
  end
end
