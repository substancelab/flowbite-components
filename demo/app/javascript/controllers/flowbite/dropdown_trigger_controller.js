// Installed by flowbite-components 0.4.0.
// Update using bin/rails generate flowbite_components:behavior dropdown
import { Controller } from '@hotwired/stimulus'

// Shows, hides, or toggles the menu of a Flowbite::Dropdown rendered with
// behavior: :stimulus, like the data-dropdown-toggle attribute of
// flowbite.js. The button of the dropdown uses this to toggle the menu.
// The menu is positioned next to the element that showed it.
//
// Use Flowbite::Dropdown.trigger_options to render the data attributes for
// other elements:
//
//   <%= render(Flowbite::Button.new(**Flowbite::Dropdown.trigger_options("user-menu"))) { "Show menu" } %>
export default class extends Controller {
  static outlets = ['flowbite--dropdown']

  hide () {
    this.flowbiteDropdownOutlets.forEach((dropdown) => dropdown.hide())
  }

  show () {
    this.flowbiteDropdownOutlets.forEach((dropdown) => dropdown.show(this.element))
  }

  toggle () {
    this.flowbiteDropdownOutlets.forEach((dropdown) => dropdown.toggle(this.element))
  }
}
