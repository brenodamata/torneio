import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

// Connects to data-controller="group-standings"
export default class extends Controller {
  static values = {
    groupId: Number
  }

  connect() {
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create(
      { channel: "GroupStandingsChannel", group_id: this.groupIdValue },
      {
        connected: this._connected.bind(this),
        disconnected: this._disconnected.bind(this),
        received: this._received.bind(this)
      }
    )
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    if (this.consumer) {
      this.consumer.disconnect()
    }
  }

  _connected() {
    console.log("Connected to GroupStandingsChannel for group", this.groupIdValue)
  }

  _disconnected() {
    console.log("Disconnected from GroupStandingsChannel")
  }

  _received(data) {
    console.log("Received standings update:", data)
    
    // Find the standings table body
    const standingsTableBody = this.element.querySelector("tbody")
    
    if (standingsTableBody && data.html) {
      // Replace the table body with the new HTML
      standingsTableBody.outerHTML = data.html
      
      // Add a subtle animation to indicate the update
      const newTableBody = this.element.querySelector("tbody")
      if (newTableBody) {
        newTableBody.classList.add("standings-updated")
        setTimeout(() => {
          newTableBody.classList.remove("standings-updated")
        }, 1000)
      }
    }
  }
}
