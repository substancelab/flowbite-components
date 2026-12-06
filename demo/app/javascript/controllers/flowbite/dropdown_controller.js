// Installed by flowbite-components 0.4.0.
// Update using bin/rails generate flowbite_components:behavior dropdown
import { Controller } from '@hotwired/stimulus'
import { autoUpdate, computePosition, flip, offset, shift } from '@floating-ui/dom'

const TRIGGER_CONTROLLER = 'flowbite--dropdown-trigger'

// Shows and hides the menu of a Flowbite::Dropdown rendered with
// behavior: :stimulus, the same way flowbite.js does.
//
// Elements toggling the menu, ie those with an aria-expanded attribute and an
// aria-controls attribute pointing to the menu, get aria-expanded set to
// whether the menu is shown.
//
// While shown, the menu is positioned next to the trigger that showed it
// using Floating UI, flipping and shifting it to stay on screen, and is
// hidden again by clicking outside of it.
//
// Position the menu using the placement value, ie:
//
//   data-flowbite--dropdown-placement-value="right-start"
//
// Show the menu from outside using the flowbite--dropdown-trigger controller,
// which the button of the dropdown also uses.
//
// Dispatches flowbite--dropdown:show and flowbite--dropdown:hide.
//
// Requires @floating-ui/dom.
export default class extends Controller {
  static values = {
    offset: { type: Number, default: 10 },
    placement: { type: String, default: 'bottom' }
  }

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
    this.updateTriggers()

    this.stopPositioning()
    document.body.removeEventListener('click', this.handleOutsideClick, true)

    this.dispatch('hide')
  }

  // Shows the menu next to reference, the element that triggered it. Defaults
  // to the button of the dropdown, see defaultReference.
  show (reference) {
    if (this.visible) return

    this.element.classList.add('block')
    this.element.classList.remove('hidden')
    this.element.removeAttribute('aria-hidden')
    this.visible = true
    this.updateTriggers()

    this.startPositioning(reference instanceof window.Element ? reference : this.defaultReference())
    document.body.addEventListener('click', this.handleOutsideClick, true)

    this.dispatch('show')
  }

  toggle (reference) {
    this.visible ? this.hide() : this.show(reference)
  }

  // The element labelling the menu, which is the button of the dropdown.
  // Falls back to the element rendered before the menu, which is the trigger,
  // ie when a custom trigger doesn't label the menu.
  defaultReference () {
    const labelledBy = this.element.querySelector('[aria-labelledby]')?.getAttribute('aria-labelledby')
    return (labelledBy && document.getElementById(labelledBy)) || this.element.previousElementSibling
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

  // Tells the elements toggling the menu whether it is shown. Elements only
  // showing or hiding it don't expand anything, so have no aria-expanded.
  updateTriggers () {
    if (!this.element.id) return

    const triggers = document.querySelectorAll(`[aria-controls~="${window.CSS.escape(this.element.id)}"][aria-expanded]`)
    triggers.forEach((trigger) => trigger.setAttribute('aria-expanded', String(this.visible)))
  }

  startPositioning (reference) {
    if (!reference) return

    // Floating UI measures the menu as positioned absolutely, so take it out
    // of the flow before the first position is computed
    if (!this.element.style.position) {
      Object.assign(this.element.style, { left: '0', position: 'absolute', top: '0' })
    }

    this.stopAutoUpdate = autoUpdate(reference, this.element, () => {
      computePosition(reference, this.element, {
        middleware: [offset(this.offsetValue), flip(), shift()],
        placement: this.placementValue
      }).then(({ x, y }) => {
        Object.assign(this.element.style, { left: `${x}px`, position: 'absolute', top: `${y}px` })
      })
    })
  }

  stopPositioning () {
    if (!this.stopAutoUpdate) return

    this.stopAutoUpdate()
    this.stopAutoUpdate = null
  }
}
