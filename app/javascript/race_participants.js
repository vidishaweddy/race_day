// Race participant management for new/edit race forms
function initParticipantForm() {
  const addButton = document.getElementById('add-participant');
  const participantsContainer = document.getElementById('participants');
  const template = document.getElementById('participant-template');
  
  if (!addButton || !participantsContainer || !template) {
    return;
  }
  
  function updateRowStriping() {
    const rows = participantsContainer.querySelectorAll('.participant-row:not([style*="display: none"])');
    rows.forEach((row, index) => {
      row.classList.remove('bg-white', 'bg-gray-50');
      row.classList.add(index % 2 === 0 ? 'bg-white' : 'bg-gray-50');
    });
  }
  
  updateRowStriping();
  
  addButton.onclick = function(e) {
    e.preventDefault();
    
    const timestamp = new Date().getTime();
    let content = template.textContent || template.innerHTML;
    content = content.replace(/NEW_RECORD/g, timestamp);
    
    participantsContainer.insertAdjacentHTML('beforeend', content);
    updateRowStriping();
    
    return false;
  };
  
  participantsContainer.onclick = function(e) {
    if (e.target.classList.contains('remove-participant')) {
      e.preventDefault();
      const row = e.target.closest('tr');
      const destroyField = row.querySelector('input[name*="_destroy"]');
      
      if (destroyField) {
        destroyField.value = '1';
        row.style.display = 'none';
      } else {
        row.remove();
      }
      
      updateRowStriping();
      return false;
    }
  };
}

// Export init function
export function init() {
  initParticipantForm();
}
