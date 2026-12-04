# frozen_string_literal: true

require "rails/generators"

module FlowbiteComponents
  module Generators
    # Copies the Stimulus controllers for the given components into the
    # application, where stimulus-rails registers them automatically, ie as
    # `flowbite--toast`.
    #
    # Re-run the generator after upgrading flowbite-components to update the
    # controllers.
    #
    # @example
    #   bin/rails generate flowbite_components:behavior toast
    class BehaviorGenerator < Rails::Generators::Base
      CONTROLLERS_PATH = File.expand_path("../../../../app/javascript/flowbite_components/controllers", __dir__)

      class << self
        # @return [Array<String>] The components with Stimulus controllers.
        #   Controllers prefixed by another component's name, ie
        #   drawer_trigger_controller.js, belong to that component.
        def available_behaviors
          names = controller_names
          names.reject { |name| names.any? { |other| name.start_with?("#{other}_") } }.sort
        end

        # @return [Array<String>] The npm packages imported by the controllers
        #   for behavior besides Stimulus itself, ie ["stimulus-use"].
        def dependencies_for(behavior)
          controllers_for(behavior).flat_map { |name|
            File.read(File.join(CONTROLLERS_PATH, "#{name}_controller.js")).scan(/^import .* from ['"]([^'"]+)['"]/).flatten
          }.uniq - ["@hotwired/stimulus"]
        end

        # @return [Array<String>] The names of the controllers for behavior,
        #   ie ["drawer", "drawer_trigger"].
        def controllers_for(behavior)
          controller_names.select { |name| name == behavior || name.start_with?("#{behavior}_") }.sort
        end

        private

        def controller_names
          Dir.children(CONTROLLERS_PATH).map { |file| file.delete_suffix("_controller.js") }
        end
      end

      desc "Copies the Stimulus controllers for the given components into " \
        "app/javascript/controllers/flowbite. Available components: " \
        "#{available_behaviors.join(", ")}"

      argument :behaviors, banner: "component component", type: :array

      def check_behaviors
        unknown = behaviors - self.class.available_behaviors
        return if unknown.empty?

        raise Thor::Error,
          "Unknown behavior #{unknown.map(&:inspect).join(", ")}. Available: #{self.class.available_behaviors.join(", ")}"
      end

      def copy_controllers
        behaviors.each do |behavior|
          self.class.controllers_for(behavior).each do |name|
            create_file(
              "app/javascript/controllers/flowbite/#{name}_controller.js",
              header(behavior) + File.read(File.join(CONTROLLERS_PATH, "#{name}_controller.js"))
            )
          end
        end
      end

      def show_dependencies
        packages = behaviors.flat_map { |behavior| self.class.dependencies_for(behavior) }.uniq
        return if packages.empty?

        say <<~TEXT

          The Stimulus controllers require #{packages.join(" and ")}. Add
          #{packages.one? ? "it" : "them"} to your application using either

            bin/importmap pin #{packages.join(" ")}

          or

            npm install #{packages.join(" ")}
        TEXT
      end

      def show_manifest_update
        say <<~TEXT

          If your application registers its Stimulus controllers in
          app/javascript/controllers/index.js, ie when using jsbundling-rails,
          update it using

            bin/rails stimulus:manifest:update
        TEXT
      end

      private

      def header(behavior)
        <<~JS
          // Installed by flowbite-components #{Flowbite::Components::VERSION}.
          // Update using bin/rails generate flowbite_components:behavior #{behavior}
        JS
      end
    end
  end
end
