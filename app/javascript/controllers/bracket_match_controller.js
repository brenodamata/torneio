import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="bracket-match"
export default class extends Controller {
  static values = { id: Number }

  handleSubmit(event) {
    // After form submission, provide visual feedback
    const form = event.target
    const submitButton = form.querySelector('[type="submit"]')

    if (submitButton) {
      submitButton.disabled = true
      submitButton.textContent = "Saving..."
    }

    // The form will be replaced by Turbo after successful submission
    // so we don't need to re-enable the button
  }
}
