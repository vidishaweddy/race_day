// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import { init as initRaceParticipants } from "./race_participants"

// Initialize on both DOMContentLoaded and Turbo load
function initialize() {
  initRaceParticipants();
}

// For initial page load
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initialize);
} else {
  initialize();
}

// For Turbo navigation and form submissions
document.addEventListener('turbo:load', initialize);
document.addEventListener('turbo:render', initialize);
document.addEventListener('turbo:frame-render', initialize);
