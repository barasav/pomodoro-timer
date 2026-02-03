import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { seconds: Number, running: Boolean, autoStart: Boolean }
  static targets = ["display", "remainingSeconds"]

  POMODORO_DURATION = 1500 // 25 minutes

  connect() {
    this.startTime = this.secondsValue
    this.isRunning = false
    this.alertShown = false
    this.updateDisplay()

    const shouldAutoStart = (this.hasRunningValue && this.runningValue) ||
                           (this.hasAutoStartValue && this.autoStartValue)

    if (shouldAutoStart) {
      setTimeout(() => this.start(), 100)
    }
  }

  disconnect() {
    this.stopTimer()
  }

  start() {
    if (this.isRunning) return

    this.isRunning = true
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  beforePauseSubmit(event) {
    if (!this.isRunning) {
      event.preventDefault()
      return
    }

    this.stopTimer()
    if (this.hasRemainingSecondsTarget) {
      this.remainingSecondsTarget.value = this.startTime
    }
  }

  tick() {
    if (this.startTime <= 0) {
      this.stopTimer()
      if (!this.alertShown) {
        this.alertShown = true
        alert("🍅 Pomodoro done!")
      }
      return
    }

    this.updateDisplay()
    this.startTime -= 1
  }

  updateDisplay() {
    const minutes = String(Math.floor(this.startTime / 60)).padStart(2, "0")
    const seconds = String(this.startTime % 60).padStart(2, "0")
    const timeDisplay = this.element.querySelector("h2")
    if (timeDisplay) {
      timeDisplay.innerText = `${minutes}:${seconds}`
    }
  }

  stopTimer() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = null
    }
    this.isRunning = false
  }

}
