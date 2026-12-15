/* Save Poor - small helpers shared by every page */
(function () {
  // Dashboard menu toggle on small screens
  var toggle = document.querySelector('.nav-toggle');
  if (toggle) {
    toggle.addEventListener('click', function () {
      var bar = document.getElementById('sidebar');
      var open = bar.classList.toggle('is-open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      toggle.textContent = open ? 'Close' : 'Menu';
    });
  }

  // Dismiss the flash message
  document.addEventListener('click', function (e) {
    if (e.target.closest('.flash-close')) {
      e.target.closest('.flash').remove();
    }
  });

  // Ask before deleting a record
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-confirm]');
    if (btn && !window.confirm(btn.getAttribute('data-confirm'))) {
      e.preventDefault();
    }
  });
})();
