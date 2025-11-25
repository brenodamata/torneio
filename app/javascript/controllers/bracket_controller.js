import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

// Connects to data-controller="bracket"
export default class extends Controller {
  static values = { id: Number }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "BracketChannel", bracket_id: this.idValue },
      {
        received: (data) => this.handleUpdate(data)
      }
    )
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  handleUpdate(data) {
    if (data.action === "match_updated") {
      // Reload the page to show updated bracket
      // In a more advanced implementation, we could update just the affected matches
      if (data.bracket_complete) {
        // Show celebration or confetti for tournament completion
        this.showCompletionMessage(data)
      }

      // Reload to show updated standings and advanced teams
      setTimeout(() => {
        window.location.reload()
      }, 500)
    }
  }

  showCompletionMessage(data) {
    // Simple alert for now - could be enhanced with a modal or notification
    console.log("Tournament completed!", data)
  }
}
