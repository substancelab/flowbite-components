require "test_helper"
require "rails/generators/test_case"
require "generators/flowbite_components/behavior/behavior_generator"

class FlowbiteComponents::Generators::BehaviorGeneratorTest < Rails::Generators::TestCase
  tests FlowbiteComponents::Generators::BehaviorGenerator
  destination File.expand_path("../../../tmp/generators", __dir__)
  setup :prepare_destination

  def test_copies_controller
    run_generator ["toast"]

    assert_file "app/javascript/controllers/flowbite/toast_controller.js" do |content|
      assert_includes content, "Installed by flowbite-components #{Flowbite::Components::VERSION}."
      assert_match(/export default class extends Controller/, content)
    end
  end

  def test_copies_all_controllers_for_component
    run_generator ["drawer"]

    assert_file "app/javascript/controllers/flowbite/drawer_controller.js"
    assert_file "app/javascript/controllers/flowbite/drawer_trigger_controller.js" do |content|
      assert_includes content, "Update using bin/rails generate flowbite_components:behavior drawer"
    end
  end

  def test_copies_only_controllers_for_given_component
    run_generator ["toast"]

    assert_no_file "app/javascript/controllers/flowbite/drawer_controller.js"
  end

  def test_mentions_stimulus_use_dependency
    output = run_generator ["toast"]

    assert_match(/bin\/importmap pin stimulus-use/, output)
  end

  def test_mentions_floating_ui_dependency_for_dropdown
    output = run_generator ["dropdown"]

    assert_match(/bin\/importmap pin @floating-ui\/dom/, output)
    assert_no_match(/stimulus-use/, output)
  end

  def test_mentions_all_dependencies_once
    output = run_generator ["toast", "dropdown", "toast"]

    assert_match(/bin\/importmap pin stimulus-use @floating-ui\/dom$/, output)
  end

  def test_mentions_no_dependencies_for_drawer
    output = run_generator ["drawer"]

    assert_no_match(/importmap pin/, output)
    assert_match(/bin\/rails stimulus:manifest:update/, output)
  end

  def test_dependencies_for
    assert_equal ["stimulus-use"], FlowbiteComponents::Generators::BehaviorGenerator.dependencies_for("toast")
    assert_equal ["@floating-ui/dom"], FlowbiteComponents::Generators::BehaviorGenerator.dependencies_for("dropdown")
    assert_equal [], FlowbiteComponents::Generators::BehaviorGenerator.dependencies_for("drawer")
  end

  def test_mentions_updating_stimulus_manifest
    output = run_generator ["toast"]

    assert_match(/bin\/rails stimulus:manifest:update/, output)
  end

  def test_rejects_unknown_behavior
    assert_raises(Thor::Error) do
      run_generator ["nonexistent"], debug: true
    end

    assert_no_file "app/javascript/controllers/flowbite/nonexistent_controller.js"
  end

  def test_copies_nothing_when_any_behavior_is_unknown
    assert_raises(Thor::Error) do
      run_generator ["toast", "nonexistent"], debug: true
    end

    assert_no_file "app/javascript/controllers/flowbite/toast_controller.js"
  end

  def test_lists_available_behaviors
    assert_equal ["drawer", "dropdown", "modal", "toast"], FlowbiteComponents::Generators::BehaviorGenerator.available_behaviors
  end
end
