import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { seconds: Number, running: Boolean, autoStart: Boolean }
  static targets = ["display"]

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
    this.updateButtonStates()
  }

  resume() {
    this.savePauseState(false)
  }

  pause() {
    if (!this.isRunning) return

    this.stopTimer()
    this.updateButtonStates()
    this.savePauseState(true, this.startTime)
  }

  reset() {
    this.stopTimer()
    this.startTime = this.POMODORO_DURATION
    this.alertShown = false
    this.updateDisplay()
    this.updateButtonStates()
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

  updateButtonStates() {
    const pauseButton = this.element.querySelector('[data-action*="pause"]')
    const resumeButton = this.element.querySelector('[data-action*="resume"]')

    if (pauseButton) pauseButton.style.display = this.isRunning ? 'inline-block' : 'none'
    if (resumeButton) resumeButton.style.display = this.isRunning ? 'none' : 'inline-block'
  }

  stopTimer() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = null
    }
    this.isRunning = false
  }

  savePauseState(isPaused, remainingSeconds = null) {
    const formData = new FormData()
    if (remainingSeconds !== null) {
      formData.append('remaining_seconds', remainingSeconds)
    }

    fetch(`/pomodoros/${isPaused ? 'pause' : 'resume'}`, {
      method: 'POST',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content'),
        'Accept': 'text/vnd.turbo-stream.html'
      },
      body: formData,
      credentials: 'same-origin'
    })
    .then(response => response.ok ? response.text() : null)
    .then(html => {
      if (html && Turbo?.renderStreamMessage) {
        Turbo.renderStreamMessage(html)
        setTimeout(() => {
          const newSecondsValue = this.element.getAttribute('data-timer-seconds-value')
          if (newSecondsValue) {
            this.startTime = parseInt(newSecondsValue)
            this.updateDisplay()
          }
          if (!isPaused && !this.isRunning) {
            this.start()
          }
        }, 150)
      }
    })
    .catch(error => console.error('Error saving pause state:', error))
  }
}
