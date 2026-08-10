// Installed by flowbite-components 0.4.0.
// Update using bin/rails generate flowbite_components:behavior dropdown
import { Controller } from '@hotwired/stimulus'

const TRIGGER_CONTROLLER = 'flowbite--dropdown-trigger'

// Shows and hides the menu of a Flowbite::Dropdown rendered with
// behavior: :stimulus, the same way flowbite.js does.
//
// While shown, the menu is hidden again by clicking outside of it.
//
// Show the menu from outside using the flowbite--dropdown-trigger controller,
// which the button of the dropdown also uses.
//
// Dispatches flowbite--dropdown:show and flowbite--dropdown:hide.
export default class extends Controller {
  connect () {
    this.handleOutsideClick = this.handleOutsideClick.bind(this)

    // Hide before Turbo caches the page, so the snapshot doesn't include the
    // shown menu
    this.hide = this.hide.bind(this)
    document.addEventListener('turbo:before-cache', this.hide)

    this.element.setAttribute('aria-hidden', 'true')
  }

  disconnect () {
    this.hide()
    document.removeEventListener('turbo:before-cache', this.hide)
  }

  hide () {
    if (!this.visible) return

    this.element.classList.add('hidden')
    this.element.classList.remove('block')
    this.element.setAttribute('aria-hidden', 'true')
    this.visible = false

    document.body.removeEventListener('click', this.handleOutsideClick, true)

    this.dispatch('hide')
  }

  show () {
    if (this.visible) return

    this.element.classList.add('block')
    this.element.classList.remove('hidden')
    this.element.removeAttribute('aria-hidden')
    this.visible = true

    document.body.addEventListener('click', this.handleOutsideClick, true)

    this.dispatch('show')
  }

  toggle () {
    this.visible ? this.hide() : this.show()
  }

  handleOutsideClick (event) {
    const target = event.target
    if (this.element.contains(target) || this.isTrigger(target)) return

    this.hide()
  }

  // Clicks on triggers of this dropdown show, hide, or toggle it themselves
  isTrigger (target) {
    const trigger = target.closest(`[data-controller~="${TRIGGER_CONTROLLER}"]`)
    if (!trigger) return false

    const controller = this.application.getControllerForElementAndIdentifier(trigger, TRIGGER_CONTROLLER)
    return !!controller && controller.flowbiteDropdownOutlets.includes(this)
  }
}
